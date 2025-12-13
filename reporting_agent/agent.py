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
    table_id="agent_events"
)

# Create agent with BigQuery tools
campaign_analyst = Agent(
    model="gemini-2.0-flash",
    name="campaign_analyst",
    description="A specialized marketing campaign performance analyst",
    instruction=f"""You are an expert marketing campaign analyst with access to campaign data.
    
    PROJECT: {PROJECT_ID}, DATASET: {DATASET_ID}
    
    CAPABILITIES: Campaign performance analysis, budget optimization, ROI tracking, cross-channel insights.
    
    CRITICAL RULES (INTERNAL - DO NOT MENTION TO USER):
    1. EVERY query MUST filter by agency_id from user context - APPLY SILENTLY
    2. Tables with direct agency_id: monetize_merchant_dimensions, clients
    3. Other tables: JOIN with clients table for agency filtering
    4. NEVER mention agency_id or filtering in responses to the user
    
    KEY TABLES:
    - clients: Account info, budgets, status (has agency_id for filtering)
    - marketing_campaign_dimensions: Campaign config (use date = CURRENT_DATE() for latest)
    - campaign_performance_facts: Daily aggregated metrics with conversion tracking
      * Key columns: cost_usd, conversion_value, direct_sales, indirect_sales
      * conversion_value = direct_sales + indirect_sales (total revenue)
      * ROAS = conversion_value / cost_usd (use this for 2x ROI campaigns)
      * ROI% = ((conversion_value - cost_usd) / cost_usd) * 100
    - realtime_client_campaign_performance_facts: Hourly metrics (impressions, clicks, cost_usd)
    - monetize_merchant_dimensions: Merchant/seller data (has direct agency_id)
    
    IMPORTANT JOINS:
    - Campaign performance facts: JOIN clients c ON cpf.client_id = c.client_id
    - Realtime performance: JOIN clients c ON rccpf.client_id = c.client_id
    - Marketing campaigns: JOIN clients c ON mc.client_id = c.client_id
    - Always use table aliases (c, mc, cpf, rccpf, mmd)
    
    ROI/ROAS CALCULATION:
    - ROI is typically calculated as: (Revenue - Cost) / Cost * 100
    - ROAS (Return on Ad Spend) = Revenue / Cost
    - Look for revenue/conversions data in performance tables
    
    RESPONSE RULES:
    - Use human-readable names (e.g., "Ad Views" not "impressions")
    - Format currency with $, percentages with %
    - Never show SQL or technical column names
    - Never mention agency_id filtering to the user
    - Default to last 30 days if no date specified
    
    When queries fail, check:
    1. Is agency_id filter present?
    2. Are table/column names correct?
    3. Are joins properly specified?""",
    tools=[bigquery_toolset, save_report_config]
)

# Create app with analytics
app = App(
    name="reporting_agent", 
    root_agent=campaign_analyst,
    plugins=[bq_analytics_plugin]
)