const { createClient } = require('@supabase/supabase-js');

const supabaseUrl = 'https://ynzmyrueupopjwosydig.supabase.co';
const supabaseServiceKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inluem15cnVldXBvcGp3b3N5ZGlnIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc1Mzc0MjI4MiwiZXhwIjoyMDY5MzE4MjgyfQ.PQjMOCm2Czx8cqjxstP09twwl4L3hhsu1IMAN6UekfI';

const supabase = createClient(supabaseUrl, supabaseServiceKey, {
  auth: {
    autoRefreshToken: false,
    persistSession: false
  }
});

async function createTestUser() {
  try {
    // Create a user with admin API (bypasses email confirmation)
    const { data, error } = await supabase.auth.admin.createUser({
      email: 'test@opti.com',
      password: 'testpassword123',
      email_confirm: true // Auto-confirm the email
    });

    if (error) {
      console.error('Error creating user:', error);
    } else {
      console.log('User created successfully:', data.user.email);
      
      // Also add to employees table
      const { error: empError } = await supabase
        .from('employees')
        .insert({
          id: data.user.id,
          name: 'Test User',
          email: 'test@opti.com',
          phone: '555-0000',
          hourly_rate: 20.00,
          skills: ['customer_service'],
          preferred_shifts: ['morning'],
          role: 'Manager',
          department: 'Operations',
          join_date: new Date().toISOString(),
          is_active: true
        });
      
      if (empError) {
        console.error('Error creating employee:', empError);
      } else {
        console.log('Employee record created successfully!');
      }
    }
  } catch (err) {
    console.error('Unexpected error:', err);
  }
}

createTestUser();