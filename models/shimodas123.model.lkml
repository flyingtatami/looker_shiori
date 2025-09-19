connection: "test_ml_123_shimodas"

datagroup: shimodas123_default_datagroup {
  # sql_trigger: SELECT MAX(id) FROM etl_log;;
  max_cache_age: "1 hour"
}

persist_with: shimodas123_default_datagroup

