<div class="home-container">
  <h1>Old York Court Records System</h1>
  <p class="subtitle">Historical court records from Old York, Maine (1600-1800)</p>
  
  <% if user_signed_in? %>
    <div class="welcome-section">
      <h2>Welcome back, <%= current_user.name %>!</h2>
      
      <div class="quick-links">
        <h3>Browse Records</h3>
        <div class="link-grid">
          <%= link_to people_path, class: "link-card" do %>
            <h4>People</h4>
            <p>Browse historical persons in court records</p>
          <% end %>
          
          <%= link_to courts_path, class: "link-card" do %>
            <h4>Courts</h4>
            <p>View court locations and jurisdictions</p>
          <% end %>
          
          <%= link_to court_cases_path, class: "link-card" do %>
            <h4>Cases</h4>
            <p>Explore court cases from 1600-1800</p>
          <% end %>
          
          <%= link_to accusations_path, class: "link-card" do %>
            <h4>Accusations</h4>
            <p>Types of charges and accusations</p>
          <% end %>
        </div>
      </div>
      
      <% if current_user.admin? %>
        <div class="admin-section">
          <h3>Admin Tools</h3>
          <%= link_to "Go to Admin Dashboard", admin_dashboard_path, class: "btn btn-admin" %>
        </div>
      <% end %>
    </div>
  <% else %>
    <div class="auth-section">
      <p>Sign in to access historical court records</p>
      <div class="auth-buttons">
        <%= link_to "Sign In", new_user_session_path, class: "btn btn-primary" %>
        <%= link_to "Sign Up", new_user_registration_path, class: "btn btn-secondary" %>
      </div>
    </div>
  <% end %>
</div>