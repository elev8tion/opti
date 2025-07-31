# Setting up OPTI Database in Supabase

## Quick Setup Instructions

### Method 1: Using Supabase Dashboard (Easiest)

1. **Open your Supabase project**: 
   - Go to https://app.supabase.com
   - Select your project

2. **Navigate to SQL Editor**:
   - Click on "SQL Editor" in the left sidebar
   - Click "New query"

3. **Run the schema**:
   - Copy the entire contents of `supabase_schema.sql`
   - Paste it into the SQL editor
   - Click "Run" (or press Cmd/Ctrl + Enter)

4. **Verify the setup**:
   - Go to "Table Editor" in the sidebar
   - You should see all the tables created

### Method 2: Using Supabase CLI (Advanced)

First, install Supabase CLI if you haven't already:

```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Or using npm
npm install -g supabase
```

Then run these commands:

```bash
# Initialize Supabase in your project
cd /Users/cc/OPTI
supabase init

# Link to your remote project
supabase link --project-ref ynzmyrueupopjwosydig

# Run the migration
supabase db push < supabase_schema.sql
```

### Method 3: Using psql (Direct Connection)

```bash
# Get your database URL from Supabase dashboard
# Settings > Database > Connection string

# Run the schema
psql "postgresql://postgres:[YOUR-PASSWORD]@db.ynzmyrueupopjwosydig.supabase.co:5432/postgres" < supabase_schema.sql
```

## Verify Your Setup

After running the schema, verify everything is working:

1. **Check Tables**: Go to Table Editor in Supabase dashboard
2. **Check Demo Data**: The `employees` table should have 5 demo employees
3. **Test the App**: Run `flutter run` in your OPTI project

## Enable Authentication

To use the app with authentication:

1. Go to Authentication > Providers in Supabase
2. Enable "Email" provider
3. Configure email templates if needed

## Create Test User

Run this SQL to create a test user that matches the demo data:

```sql
-- Create auth user for Sarah Johnson (password: test123)
INSERT INTO auth.users (id, email, encrypted_password, email_confirmed_at, created_at, updated_at)
VALUES (
    '11111111-1111-1111-1111-111111111111',
    'sarah@example.com',
    crypt('test123', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW()
);
```

## Troubleshooting

If you encounter issues:

1. **Permission Errors**: Make sure RLS is properly configured
2. **Connection Issues**: Check your `.env` file has correct credentials
3. **Missing Tables**: Re-run the entire schema file

## Next Steps

1. Run the Flutter app: `flutter run`
2. Login with demo account or create new account
3. Test the genetic algorithm by clicking "Generate Schedule"

The app will work with the demo data immediately!