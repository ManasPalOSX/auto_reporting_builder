# Campaign Performance Knowledge Base

This directory contains all the centralized knowledge for the Campaign Performance Reporting Agent.

## Structure

### 📁 data_dictionary/
- **tables.json**: Complete table schemas, descriptions, and relationships
- **columns.json**: All column definitions with business descriptions
- **relationships.json**: Explicit table relationships and join conditions

### 📁 business_terminology/
- **glossary.json**: Business terms and acronyms (ROI, CTR, CPA, etc.)
- **metrics_definitions.json**: How business metrics are calculated
- **column_mappings.json**: Technical to human-readable name translations

### 📁 security_rules/
- **agency_filtering.json**: Mandatory agency-level filtering requirements
- **data_access_patterns.json**: Allowed query patterns and restrictions

### 📁 query_templates/
- **common_queries.json**: Pre-built query templates for common requests
- **join_patterns.json**: Correct join patterns between tables
- **aggregation_patterns.json**: Common aggregation and grouping patterns

### 📁 agent_instructions/
- **capabilities.json**: What the agent can do and how to present it
- **response_formatting.json**: Guidelines for formatting responses
- **conversation_guidelines.json**: How to interact with users

### 📁 validation_rules/
- **query_validation.json**: Rules for validating generated queries
- **business_rules.json**: Business logic and constraints

## Usage

The agent loads this knowledge on startup and uses it to:
1. Generate accurate SQL queries with proper joins
2. Apply security filters (agency_id) consistently
3. Translate technical terms to business-friendly language
4. Validate queries before execution
5. Format responses appropriately for users

## Maintenance

When updating knowledge:
1. Update the appropriate JSON file
2. Test the agent to ensure it loads correctly
3. Commit changes with descriptive messages
4. Document any breaking changes

## Version History

- v1.0 (2024-12-13): Initial consolidation from scattered sources