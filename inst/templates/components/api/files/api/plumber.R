#* Health check
#* @get /health
function() list(status = "ok")

# Add a prediction endpoint only after defining and testing an input schema.
