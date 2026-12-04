# <h1black>Welcome — </h1black><h1blue>Hands-On Lab</h1blue>

### <h1sub>Why Are We Here?</h1sub>

To learn about Snowflake with a hands-on approach.

### <h1sub>The Lab Environment</h1sub>

A complete lab environment has been built for you automatically. This includes:

- **Snowflake Account**: `{{ getenv("DATAOPS_SNOWFLAKE_ACCOUNT","unknown") }}`
- **User**: `{{ getenv("EVENT_USER_NAME","unknown") }}`
- **Snowflake Virtual Warehouse**: `{{ getenv("EVENT_WAREHOUSE","unknown") }}`
- **Snowflake Database**: `{{ getenv("DATAOPS_DATABASE","unknown") }}`
- **Schema**: `{{ getenv("EVENT_SCHEMA","unknown") }}`

!!! warning "This lab environment will disappear!"

    This event is due to end at `{{ getenv("EVENT_DECOMMISSION_DATETIME","unknown") }}`, at which point access will be restricted and accounts will be removed.

### <h1sub>Structure of the Session</h1sub>

This walkthrough contains everything you need. We will also demonstrate a number of the key steps live.

### <h1sub>Getting Started</h1sub>

1. [Logging in and ready to build](step1.md)
