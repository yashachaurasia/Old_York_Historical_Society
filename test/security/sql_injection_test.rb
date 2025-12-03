require 'test_helper'

class SqlInjectionTest < ActionDispatch::IntegrationTest
  test "prevents SQL injection in person search" do
    # Try to inject DROP TABLE
    get people_path, params: { search: "'; DROP TABLE person;--" }
    assert_response :success
    
    # Verify table still exists
    assert Person.count >= 0
  end
  
  test "prevents SQL injection in person creation" do
    # Try to inject via first_name
    post people_path, params: { 
      person: { 
        first_name: "'; DROP TABLE person;--",
        last_name: "Test"
      }
    }
    
    # Should either create person with escaped name or reject
    assert_response :success
    assert Person.count >= 0
  end
  
  test "prevents UNION-based injection" do
    get people_path, params: { 
      search: "test' UNION SELECT password FROM users--" 
    }
    assert_response :success
    
    # Should not return user passwords
    assert_select 'body', text: /password/, count: 0
  end
  
  test "prevents time-based blind injection" do
    start_time = Time.now
    get people_path, params: { 
      search: "'; SELECT SLEEP(5);--" 
    }
    end_time = Time.now
    
    # Should not actually sleep
    assert (end_time - start_time) < 2, "Query took too long, possible injection"
  end
end