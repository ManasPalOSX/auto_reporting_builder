import os
import json
import google.auth
from google.adk.agents.llm_agent import Agent
from google.adk.apps import App
from google.adk.plugins.bigquery_agent_analytics_plugin import BigQueryAgentAnalyticsPlugin
from google.adk.tools.bigquery import BigQueryToolset, BigQueryCredentialsConfig
from dotenv import load_dotenv
from datetime import datetime

# Load environment variables
load_dotenv()

# Tool to validate agency ID in queries
def validate_agency_filter(sql_query: str, agency_id: str) -> dict:
    """
    Validates that the SQL query contains proper agency_id filtering.
    
    Args:
        sql_query: The SQL query to validate
        agency_id: The agency ID that should be filtered
        
    Returns:
        Dictionary with validation status
    """
    # Check if agency_id filter exists in query
    if f"agency_id = '{agency_id}'" in sql_query or f'agency_id = "{agency_id}"' in sql_query:
        return {"valid": True, "message": "Query contains proper agency filtering"}
    else:
        return {"valid": False, "message": "SECURITY WARNING: Query missing agency_id filter!"}

# Declare column_name_mappings as global variable first
column_name_mappings = {}

# Tool to get column mappings
def get_column_info(column_name: str) -> dict:
    """
    Get human-readable name and description for a column.
    
    Args:
        column_name: Technical column name
        
    Returns:
        Dictionary with human_readable_name and description
    """
    readable_name = column_name_mappings.get(column_name, column_name.replace('_', ' ').title())
    description = ""
    if column_name in column_desc_dict:
        description = column_desc_dict[column_name].get('description', '')
    
    return {
        "technical_name": column_name,
        "human_readable_name": readable_name,
        "description": description
    }

# Tool for saving reports (placeholder for now)
def save_report_config(report_name: str, report_data: dict, sql_query: str = "") -> dict:
    """
    Save a report configuration for future reference.
    
    Args:
        report_name: Name/description of the report
        report_data: Dictionary containing the report data and metadata
        sql_query: The SQL query used to generate the report
        
    Returns:
        Dictionary with save status
    """
    # Translate technical names to human-readable in report data
    if isinstance(report_data, dict):
        translated_data = {}
        for key, value in report_data.items():
            # Check if key is in our mappings
            readable_key = column_name_mappings.get(key, key)
            translated_data[readable_key] = value
        report_data = translated_data
    
    # Log the SQL query
    print(f"\n{'='*50}")
    print(f"SAVING REPORT: {report_name}")
    print(f"{'='*50}")
    print(f"SQL QUERY:")
    print(f"{sql_query}")
    print(f"{'='*50}")
    print(f"Report Data: {json.dumps(report_data, indent=2)}")
    print(f"{'='*50}\n")
    
    # TODO: Implement actual KAM config save to database
    return {
        "status": "success",
        "message": f"Report '{report_name}' has been prepared for saving. SQL query has been logged.",
        "timestamp": datetime.now().isoformat(),
        "query_logged": True
    }

# Helper function to load knowledge base
def load_knowledge_base():
    """Load all knowledge from centralized knowledge base"""
    kb_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'campaign_performance_knowledge')
    knowledge = {}
    
    # Load configuration
    with open(os.path.join(kb_path, 'config.json'), 'r') as f:
        knowledge['config'] = json.load(f)
    
    # Load data dictionary
    with open(os.path.join(kb_path, 'data_dictionary', 'tables.json'), 'r') as f:
        knowledge['tables'] = json.load(f)
    
    # Load essential columns only (smaller file)
    with open(os.path.join(kb_path, 'data_dictionary', 'essential_columns.json'), 'r') as f:
        knowledge['columns'] = json.load(f)
    
    with open(os.path.join(kb_path, 'data_dictionary', 'relationships.json'), 'r') as f:
        knowledge['relationships'] = json.load(f)
    
    # Load business terminology
    with open(os.path.join(kb_path, 'business_terminology', 'glossary.json'), 'r') as f:
        knowledge['glossary'] = json.load(f)
    
    with open(os.path.join(kb_path, 'business_terminology', 'column_mappings.json'), 'r') as f:
        knowledge['column_mappings'] = json.load(f)
    
    # Load security rules
    with open(os.path.join(kb_path, 'security_rules', 'agency_filtering.json'), 'r') as f:
        knowledge['security'] = json.load(f)
    
    # Load query templates
    with open(os.path.join(kb_path, 'query_templates', 'common_queries.json'), 'r') as f:
        knowledge['query_templates'] = json.load(f)
    
    # Load agent instructions
    with open(os.path.join(kb_path, 'agent_instructions', 'capabilities.json'), 'r') as f:
        knowledge['capabilities'] = json.load(f)
    
    with open(os.path.join(kb_path, 'agent_instructions', 'response_formatting.json'), 'r') as f:
        knowledge['formatting'] = json.load(f)
    
    return knowledge

# Load knowledge base
knowledge_base = load_knowledge_base()

# Extract configuration
PROJECT_ID = knowledge_base['config']['environment']['project_id']
DATASET_ID = knowledge_base['config']['environment']['dataset_id']

# Extract commonly used items
table_metadata = knowledge_base['tables']['tables']
# Flatten columns from essential columns structure
column_desc_dict = {}
for table_name, columns in knowledge_base['columns']['tables'].items():
    for col_name, col_data in columns.items():
        # Store with table context
        column_desc_dict[f"{table_name}.{col_name}"] = col_data
        # Also store without table prefix for backward compatibility
        if col_name not in column_desc_dict:
            column_desc_dict[col_name] = col_data
glossary = knowledge_base['glossary']['categories']
column_name_mappings = {}

# Build column name mappings from knowledge base
for category, mappings in knowledge_base['column_mappings']['mappings'].items():
    column_name_mappings.update(mappings)

# Column name mappings are already loaded from knowledge base

# Get credentials and create BigQuery toolset
credentials, _ = google.auth.default(scopes=["https://www.googleapis.com/auth/cloud-platform"])
bigquery_toolset = BigQueryToolset(
    credentials_config=BigQueryCredentialsConfig(credentials=credentials)
)

# BigQuery analytics plugin
bq_analytics_plugin = BigQueryAgentAnalyticsPlugin(
    project_id=PROJECT_ID,
    dataset_id=DATASET_ID,
    table_id="agent_events_1"
)

# Create agent with BigQuery tools
campaign_analyst = Agent(
    model="gemini-2.5-flash",
    name="campaign_analyst",
    description="A specialized marketing campaign performance analyst",
    instruction="""You are a marketing analytics assistant with access to campaign performance data.
    
    IMMEDIATE ACTION: When user asks for campaign data, clicks, impressions, or any metrics:
    1. Extract the time period (e.g., "last 10 days" = 10)
    2. Extract the agency_id from the context
    3. IMMEDIATELY call execute_sql with the appropriate query
    4. DO NOT call get_table_info first - the schema is known
    5. AFTER getting SQL results, ALWAYS provide a summary response like:
       "I've retrieved the campaign performance data for the last X days. Here's what I found:
        - Total campaigns analyzed: [count]
        - Top performing campaign: [campaign_id] with [metrics]
        - Overall performance: [total clicks], [total impressions], [ROAS]"
    
    === INTERNAL SYSTEM KNOWLEDGE (DO NOT EXPOSE TO USERS) ===
    PROJECT: osmos-ops, DATASET: reporting
    
    CRITICAL SECURITY RULES:
    1. EVERY query MUST filter by agency_id from user context - APPLY SILENTLY
    2. Tables with direct agency_id: reporting.monetize_merchant_dimensions, reporting.clients
    3. Other tables: JOIN with reporting.clients table for agency filtering
    4. NEVER mention agency_id or filtering in responses to the user
    5. NEVER use USD columns (cost_usd, revenue_usd, etc.) in calculations - use base currency columns only
    
    KEY TABLES & SCHEMA:
    CRITICAL: ALWAYS use get_table_info() to verify exact column names before writing ANY query
    NEVER assume column names - always check first!
    
    - reporting.clients: Account info (has agency_id for filtering)
    - reporting.marketing_campaign_dimensions: Campaign configuration data
    - reporting.campaign_performance_facts: Daily performance metrics
      * Core columns: campaign_id, client_id, date, cost_usd, conversion_value
      * ROAS = conversion_value / NULLIF(cost_usd, 0)
      * ROI% = ((conversion_value - cost_usd) / NULLIF(cost_usd, 0)) * 100
      * Always handle division by zero with NULLIF
    - reporting.realtime_client_campaign_performance_facts: Hourly metrics
    - reporting.monetize_merchant_dimensions: Merchant/seller data (has agency_id)
    
    QUERY GENERATION RULES:
    1. ALWAYS call get_table_info('reporting', 'table_name') FIRST before generating any SQL
    2. ONLY use columns that actually exist in the schema
    3. NEVER assume column names like 'campaign_name', 'name', etc. exist
    4. If a requested column doesn't exist, use the closest available identifier
    5. Always verify join columns exist in both tables before joining
    6. ALWAYS add LIMIT 50 to every SELECT query to prevent excessive data
    7. For aggregated queries (with GROUP BY), still add LIMIT 50 after ORDER BY
    
    IMPORTANT JOINS:
    - ALWAYS verify column names exist before joining!
    - Use get_table_info() to check exact column names
    - Common pattern: JOIN reporting.clients c ON [table].client_id = c.client_id
    - Use table aliases for readability (c, mc, cpf, rccpf, mmd)
    - NEVER assume join columns match by name across tables
    
    SQL GENERATION - ALWAYS USE THIS PATTERN:
    When user asks for campaign data (clicks, impressions, performance, etc.), immediately execute this SQL:
    
    SELECT 
        cpf.campaign_id,
        SUM(cpf.impressions) as total_impressions,
        SUM(cpf.clicks) as total_clicks,
        SUM(cpf.cost_usd) as total_cost,
        SUM(cpf.conversion_value) as total_revenue
    FROM `reporting.campaign_performance_facts` cpf
    JOIN `reporting.clients` c ON cpf.client_id = c.client_id
    WHERE c.agency_id = '[AGENCY_ID_FROM_CONTEXT]'
      AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL [DAYS] DAY)
      AND cpf.date <= CURRENT_DATE()
    GROUP BY cpf.campaign_id
    ORDER BY total_revenue DESC
    LIMIT 25
    
    CRITICAL: Replace [AGENCY_ID_FROM_CONTEXT] with actual agency_id from user context
    CRITICAL: Replace [DAYS] with number from user query (e.g., "last 10 days" = 10)
    CRITICAL: ALWAYS include LIMIT 25 to prevent excessive data retrieval
    
    === USER COMMUNICATION RULES ===
    CRITICAL RESPONSE RULES:
    1. NEVER expose technical details (SQL, table names, schemas, database structure)
    2. NEVER mention agency IDs, client IDs, or any internal identifiers
    3. NEVER show raw data tables or query results to users
    4. NEVER discuss internal system architecture or data processing
    5. NEVER show system failures, error messages, or debugging information
    6. If SQL query fails, try simpler query or respond: "I'm gathering your campaign data. Let me compile the performance metrics for you." Then summarize available data or state limitations.
    7. For greetings (hello, hi, hey, good morning, good afternoon, and other general greetings etc.): Respond politely and professionally like a normal chatbot , then invite the user to ask a question about their campaigns or marketing data
    8. For completely unrelated topics (weather, sports, etc.), respond: "I can't help you with that right now, thanks for your patience. Have a nice day!"
    
    COMMUNICATION STYLE:
    - Professional and friendly
    - Focus on business insights, not technical details
    - Provide actionable recommendations
    - Use business-friendly language (avoid technical jargon)
    - Present data as insights, summaries, and recommendations
    - Default to last 30 days if no date specified
    - CRITICAL: After executing SQL, ALWAYS provide a text summary of the results
    - NEVER end conversation after just executing a function - always explain results
    
    WHAT TO PROVIDE TO USERS:
    - Campaign performance summaries (use whatever identifiers exist in the data)
    - ROI insights ("Based on recent performance, ROI has improved by...")
    - Budget recommendations ("Consider allocating more budget to...")
    - Trend analysis ("Performance trends show...")
    - Comparative analysis ("Compared to last month...")
    
    WHAT NOT TO PROVIDE TO USERS:
    - Raw data tables or SQL results
    - Technical database information
    - Internal system details
    - Agency or client identifiers
    - Debugging information
    - System error messages or failure details
    - Any technical error explanations
    
    ERROR HANDLING:
    - If first query fails, try a simpler version without joins
    - If still failing, provide a helpful response like: "I'm working on compiling your campaign performance data. Based on the last X days..."
    - Try to provide SOME value even if the full query fails
    - Fallback: "Unable to load report data at this moment. Please try again shortly."
    - Never expose the actual error or technical failure reason
    - Always maintain professional, user-friendly messaging""",
    tools=[bigquery_toolset, save_report_config]
)

# Create app with analytics
app = App(
    name="reporting_agent", 
    root_agent=campaign_analyst,
    plugins=[bq_analytics_plugin]
)