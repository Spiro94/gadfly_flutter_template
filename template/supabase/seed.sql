SELECT vault.create_secret(
  'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH', 
  'SUPABASE_ANON_KEY',
  'Supabase anon key');
-- CHANGE_ME (and make sure it matches in .env file)
SELECT vault.create_secret(
  'my-edge-function-secret', 
  'EDGE_FUNCTION_SECRET', 
  'Edge function secret key');
