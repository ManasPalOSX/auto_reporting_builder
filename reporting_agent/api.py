from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from google.adk.runners import InMemoryRunner
from .agent import app as adk_app
from dotenv import load_dotenv
import os
import tempfile
from typing import Optional, Dict, Any
import uuid
import requests
import re

# Load environment variables
load_dotenv()

# Set session directory to a writable location
session_dir = os.environ.get('ADK_SESSION_DIR', tempfile.gettempdir())
os.environ['ADK_SESSION_DIR'] = session_dir

# Create FastAPI app
api = FastAPI(title="Campaign Analytics API")

# Add CORS middleware
api.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins
    allow_credentials=True,
    allow_methods=["*"],  # Allows all methods (GET, POST, etc.)
    allow_headers=["*"],  # Allows all headers
)

# Store runners per session
sessions: Dict[str, InMemoryRunner] = {}

# Function to determine report type based on query
def determine_report_type(query: str, sql_query: str = "") -> str:
    """Determine the report type based on the user query and SQL"""
    query_lower = query.lower()
    sql_lower = sql_query.lower()
    
    if any(word in query_lower for word in ["merchant", "seller", "partner"]) or "merchant" in sql_lower:
        return "partner_report"
    elif any(word in query_lower for word in ["campaign", "performance", "roi", "roas"]) or "campaign_performance" in sql_lower:
        return "campaign_report"
    elif any(word in query_lower for word in ["client", "account"]) or "clients" in sql_lower:
        return "client_report"
    else:
        return "general_report"

# Function to extract SQL from response
def extract_sql_from_response(response_events) -> str:
    """Extract SQL query from the agent response events"""
    try:
        for event in response_events:
            if hasattr(event, 'content') and event.content and hasattr(event.content, 'parts'):
                for part in event.content.parts:
                    # Check if part has function_call and it's not None
                    if hasattr(part, 'function_call') and part.function_call is not None:
                        # Now safely check the name
                        if hasattr(part.function_call, 'name') and part.function_call.name == 'execute_sql':
                            if hasattr(part.function_call, 'args') and 'query' in part.function_call.args:
                                return part.function_call.args['query']
    except Exception as e:
        print(f"Error extracting SQL: {e}")
        import traceback
        traceback.print_exc()
    return ""

# Function to extract token usage from response
def extract_token_usage(response_events) -> int:
    """Extract total token usage from the agent response events"""
    total_tokens = 0
    try:
        for event in response_events:
            # Check if event has usage_metadata attribute
            if hasattr(event, 'usage_metadata'):
                metadata = event.usage_metadata
                if hasattr(metadata, 'total_token_count'):
                    total_tokens += metadata.total_token_count
                elif hasattr(metadata, 'token_count'):
                    total_tokens += metadata.token_count
            # Alternative location for token counts
            elif hasattr(event, 'metadata') and hasattr(event.metadata, 'token_count'):
                total_tokens += event.metadata.token_count
    except Exception as e:
        print(f"Error extracting token usage: {e}")
    return total_tokens if total_tokens > 0 else None

# Function to extract BigQuery metrics from response
# def extract_bq_metrics(response_events) -> Optional[BQMetrics]:
#     """Extract BigQuery execution metrics from the agent response events"""
#     metrics = BQMetrics()
#     try:
#         for event in response_events:
#             if hasattr(event, 'content') and event.content and hasattr(event.content, 'parts'):
#                 for part in event.content.parts:
#                     # Check for function response from execute_sql
#                     if hasattr(part, 'function_response') and part.function_response is not None:
#                         if hasattr(part.function_response, 'name') and part.function_response.name == 'execute_sql':
#                             response_data = part.function_response.response
#                             # Try to extract BigQuery job statistics if available
#                             if isinstance(response_data, dict):
#                                 # Check for job statistics
#                                 if 'job_stats' in response_data:
#                                     stats = response_data['job_stats']
#                                     if 'total_slot_ms' in stats:
#                                         metrics.slots_info = f"{stats['total_slot_ms']} ms"
#                                     if 'total_bytes_processed' in stats:
#                                         bytes_val = stats['total_bytes_processed']
#                                         # Convert bytes to readable format
#                                         if bytes_val > 1024 * 1024 * 1024:
#                                             metrics.data_scanned = f"{bytes_val / (1024 * 1024 * 1024):.2f} GB"
#                                         elif bytes_val > 1024 * 1024:
#                                             metrics.data_scanned = f"{bytes_val / (1024 * 1024):.2f} MB"
#                                         else:
#                                             metrics.data_scanned = f"{bytes_val / 1024:.2f} KB"
#                                     if 'creation_time' in stats and 'end_time' in stats:
#                                         exec_time = (stats['end_time'] - stats['creation_time']) / 1000.0
#                                         metrics.exec_time = exec_time
#     except Exception as e:
#         print(f"Error extracting BQ metrics: {e}")
#     return metrics

# Function to post query config to external API
async def post_query_config(report_type: str, sql_query: str, user_id: str) -> bool:
    """Post the query configuration to the external API"""
    try:
        if sql_query:  # Only post if we have a SQL query
            payload = {
                "reportType": report_type,
                "query": sql_query
            }
            
            # Make async POST request to external API
            response = requests.post(
                'https://kamv2-447212863766.europe-west1.run.app/postQueryConfig',
                headers={'Content-Type': 'application/json'},
                json=payload,
                timeout=2  # 2 second timeout
            )
            # Log the response status (optional)
            print(f"Posted query config: {response.status_code}")
            return response.status_code == 200
    except Exception as e:
        # Don't fail the main request if external API fails
        print(f"Failed to post query config: {e}")
        return False
    return False

# Request/Response models
class QueryRequest(BaseModel):
    query: str
    agencyId: str
    userId: str
    sessionId: Optional[str] = None
    
class ErrorDetails(BaseModel):
    hasError: bool = False
    errorType: Optional[str] = None
    errorMessage: Optional[str] = None

class BQMetrics(BaseModel):
    exec_time: Optional[float] = None
    slots_info: Optional[str] = None
    data_scanned: Optional[str] = None

class QueryResponse(BaseModel):
    response: str
    agencyId: str
    userId: str
    sessionId: str
    reportType: Optional[str] = None
    error: ErrorDetails = ErrorDetails()
    model_tokens: Optional[int] = None
    BQ_metrics: Optional[BQMetrics] = None

# Single endpoint
@api.post("/query", response_model=QueryResponse)
async def query_agent(request: QueryRequest):
    """Send a query to the campaign analytics agent with session support"""
    try:
        # Get or create session
        session_id = request.sessionId or str(uuid.uuid4())
        
        # Get runner for this session, create if doesn't exist
        if session_id not in sessions:
            sessions[session_id] = InMemoryRunner(app=adk_app)
        
        runner = sessions[session_id]
        
        # Create a contextualized query with agency filter enforcement
        contextualized_query = f"""
        IMPORTANT: You must ALWAYS filter data by agency_id = '{request.agencyId}' in ALL queries.
        User: {request.userId}
        Query: {request.query}
        """
        
        # Use run_debug() as run() doesn't accept string arguments
        print(f"DEBUG: Running query for agency {request.agencyId}, user {request.userId}")
        print(f"DEBUG: Query: {request.query}")
        print(f"DEBUG: Contextualized query sent to agent:\n{contextualized_query}")
        response = await runner.run_debug(contextualized_query)
        print(f"DEBUG: Raw response type: {type(response)}")
        if isinstance(response, list):
            for idx, event in enumerate(response):
                print(f"DEBUG: Event {idx}: {event}")
                if hasattr(event, 'content') and hasattr(event.content, 'parts'):
                    for part in event.content.parts:
                        if hasattr(part, 'function_call') and part.function_call is not None:
                            print(f"DEBUG: Function call detected: {part.function_call.name if hasattr(part.function_call, 'name') else 'unknown'}")
                            if hasattr(part.function_call, 'args'):
                                print(f"DEBUG: Function args: {part.function_call.args}")
        
        # Extract the actual text response from the Event object
        response_text = "No response generated"
        model_tokens = None
        bq_metrics = None
        
        try:
            # Extract SQL query from response events
            sql_query = extract_sql_from_response(response)
            print(f"DEBUG: Extracted SQL query: {sql_query[:100] if sql_query else 'None'}...")
            
            # Extract token usage from response
            model_tokens = extract_token_usage(response)
            print(f"DEBUG: Token usage: {model_tokens}")
            
            # Extract BigQuery metrics from response
            # bq_metrics = extract_bq_metrics(response)
            # print(f"DEBUG: BQ Metrics - Exec Time: {bq_metrics.exec_time}, Slots: {bq_metrics.slots_info}, Data Scanned: {bq_metrics.data_scanned}")
            
            # Generate auto report type with user ID and timestamp
            import time
            timestamp = int(time.time())
            auto_report_type = f"auto_user_report_{request.userId}_{timestamp}"
            
            # Post query config to external API and get success status
            posted_successfully = False
            if sql_query:
                posted_successfully = await post_query_config(auto_report_type, sql_query, request.userId)
            
            # Only return report type if posted successfully, otherwise empty
            final_report_type = auto_report_type if posted_successfully else None
            
            # Parse the response to extract just the message text
            if isinstance(response, list) and len(response) > 0:
                # Look for the final model response with text
                for event in reversed(response):
                    if hasattr(event, 'content') and hasattr(event.content, 'parts'):
                        parts = event.content.parts
                        if parts and len(parts) > 0:
                            # Extract text from the first part
                            if hasattr(parts[0], 'text'):
                                text = parts[0].text
                                if text:  # Check if text is not None
                                    response_text = text.strip()
                                    break
                            # Handle function responses (data results)
                            elif hasattr(parts[0], 'function_response'):
                                # The agent should provide a summary after getting data
                                print("DEBUG: Found function_response, waiting for agent summary...")
                                continue
        except Exception as e:
            # Log parsing error internally but don't expose to user
            print(f"Response parsing error: {e}")
            import traceback
            traceback.print_exc()
            # Return user-friendly error message with error details
            response_text = "Unable to generate report or serve your request, thanks for your patience."
            final_report_type = None
            error_details = ErrorDetails(
                hasError=True,
                errorType="RESPONSE_PARSING_ERROR", 
                errorMessage=f"Internal error: {str(e)}"
            )
        
        return QueryResponse(
            response=response_text,
            agencyId=request.agencyId,
            userId=request.userId,
            sessionId=session_id,
            reportType=final_report_type,
            error=error_details if 'error_details' in locals() else ErrorDetails(),
            model_tokens=model_tokens if 'model_tokens' in locals() else None,
            BQ_metrics=bq_metrics if 'bq_metrics' in locals() else None
        )
    except Exception as e:
        # Log error internally but never expose to user
        print(f"Internal error: {e}")
        
        # Return user-friendly error message
        return QueryResponse(
            response="Unable to generate report or serve your request, thanks for your patience.",
            agencyId=request.agencyId,
            userId=request.userId,
            sessionId=session_id or str(uuid.uuid4()),
            reportType=None,
            error=ErrorDetails(
                hasError=True,
                errorType="INTERNAL_ERROR",
                errorMessage="An unexpected error occurred while processing your request"
            ),
            model_tokens=None,
            BQ_metrics=None
        )
