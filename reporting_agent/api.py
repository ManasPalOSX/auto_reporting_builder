from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from google.adk.runners import InMemoryRunner
from .agent import app as adk_app
from dotenv import load_dotenv
import os
import tempfile
from typing import Optional, Dict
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
            if hasattr(event, 'content') and hasattr(event.content, 'parts'):
                for part in event.content.parts:
                    if hasattr(part, 'function_call') and part.function_call.name == 'execute_sql':
                        if 'query' in part.function_call.args:
                            return part.function_call.args['query']
    except Exception:
        pass
    return ""

# Function to post query config to external API
async def post_query_config(report_type: str, sql_query: str) -> None:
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
                timeout=5  # 5 second timeout
            )
            # Log the response status (optional)
            print(f"Posted query config: {response.status_code}")
    except Exception as e:
        # Don't fail the main request if external API fails
        print(f"Failed to post query config: {e}")

# Request/Response models
class QueryRequest(BaseModel):
    query: str
    agencyId: str
    userId: str
    sessionId: Optional[str] = None
    
class QueryResponse(BaseModel):
    response: str
    agencyId: str
    userId: str
    sessionId: str
    reportType: Optional[str] = None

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
        response = await runner.run_debug(contextualized_query)
        
        # Extract the actual text response from the Event object
        response_text = "No response generated"
        
        try:
            # Extract SQL query from response events
            sql_query = extract_sql_from_response(response)
            
            # Determine report type
            report_type = determine_report_type(request.query, sql_query)
            
            # Post query config to external API (async, non-blocking)
            if sql_query:
                await post_query_config(report_type, sql_query)
            
            # Parse the response to extract just the message text
            if isinstance(response, list) and len(response) > 0:
                # Get the last event's content (usually contains the final response)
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
        except Exception as e:
            # If parsing fails, use the raw response
            response_text = str(response)
            report_type = determine_report_type(request.query)
        
        return QueryResponse(
            response=response_text,
            agencyId=request.agencyId,
            userId=request.userId,
            sessionId=session_id,
            reportType=report_type
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
