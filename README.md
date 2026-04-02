# README: Old York Historical Society Database System
## Installation & Setup Guide

**CS5200 Database Management Systems - Fall 2025**  
**Version:** 1.0  
**Last Updated:** December 11, 2025

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [System Requirements](#2-system-requirements)
3. [Installation Instructions](#3-installation-instructions)
4. [Technology Stack Details](#4-technology-stack-details)
5. [Environment Variables](#5-environment-variables)
6. [Common Setup Issues and Solutions](#6-common-setup-issues-and-solutions)
7. [Accessing the Application](#7-accessing-the-application)
8. [Testing the Installation](#8-testing-the-installation)
9. [Troubleshooting Resources](#9-troubleshooting-resources)

---

## 1. Project Overview

The Old York Historical Society Database System is a comprehensive web-based court records management system designed to digitize and preserve historical court cases from York, Maine, as old as from 17th century. It is a growing database with historians at the Old York Historical Society entering the data manually into Excel sheets by reading the microfilms. The system intends at replacing scattered spreadsheets with a structured relational database and an intuitive web application, enabling staff, volunteers, and researchers to efficiently enter, browse, and maintain historical court case data.

---

## 2. System Requirements

### 2.1. Hardware Requirements

- **Development Machine:** macOS, Windows (or WSL), or Linux
- **Minimum RAM:** 8GB (16GB recommended)
- **Disk Space:** ~2GB for application code, Conda environment, and logs
- **No special hardware restrictions**

### 2.2. Software Requirements

**Core runtime (managed by Conda + Bundler – no manual install needed):**
- Ruby 3.2.x
- Ruby on Rails 7.2.x
- Bundler 2.4+
- mysql2 gem and MySQL client libraries

These are provisioned automatically via the Conda environment defined in `oyhsenv.yml` and the `setup_and_run.sh` script in the source code.

**External tools you must install:**
- **Conda** (Miniconda / Anaconda / Miniforge / Mambaforge)
- **Git** for version control
- **Package manager** (used by the setup script to install system dependencies):
  - macOS: Homebrew
  - Linux: apt (or another package manager with similar capabilities)

**Database (remote):**
- An existing remote MySQL database provided by the stakeholder, with:
  - DB_HOST, DB_PORT (default 3306)
  - DB_NAME
  - DB_USER and DB_PASSWORD
- The user must have permission to connect and run schema changes (or at least read/write tables, depending on environment).

**Frontend:**
- Modern web browser (Chrome 90+, Firefox 88+, Safari 14+, Edge 90+)
- JavaScript enabled

---

## 3. Installation Instructions

The recommended way to set up and run the application is via the helper script `setup_and_run.sh`, which uses the Conda environment in `oyhsenv.yml` and connects to the stakeholder's remote MySQL database.

### Step 1: Install Prerequisites

1. **Install Conda** (Miniconda / Anaconda / Miniforge / Mambaforge)
   - Confirm installation:
```bash
     conda --version
```

2. **Install Git**
   - Confirm installation:
```bash
     git --version
```

3. **Install a system package manager** (if not already installed):
   - **macOS:** [Homebrew](https://brew.sh/)
```bash
     /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```
   - **Linux:** ensure you can run `sudo apt-get install` (or equivalent)

You do not need to manually install Ruby or a local MySQL server; the script and Conda handle the runtime and MySQL client libraries.

### Step 2: Clone the [Repository](https://github.com/yashachaurasia/Old_York_Historical_Society)
Using Https:
```bash
git clone https://github.com/yashachaurasia/Old_York_Historical_Society.git
cd oyhs_court_records
```

or

Using SSH:
```bash
git clone git@github.com:yashachaurasia/Old_York_Historical_Society.git
cd oyhs_court_records
```

You should see files such as `Gemfile`, `oyhsenv.yml`, `setup_and_run.sh`, `db/schema.rb`, `db/structure.sql` and the `app/` directory.

### Step 3: Configure Database Connection

The application reads database credentials from `.env.development.local`. If the file does not exist, `setup_and_run.sh` will prompt you for:
```
DB_NAME (e.g., oyhs_court_records):
DB_USER:
DB_PASSWORD:
DB_HOST (e.g., stakeholder.mysql.host.com):
```

Alternatively, you can create `.env.development.local` manually in the project root:
```bash
# Rails development DB connection (remote MySQL)
DB_NAME=oyhs_court_records
DB_USER=your_mysql_username
DB_PASSWORD=your_mysql_password
DB_HOST=stakeholder.mysql.host.com
DB_PORT=3306
```

**Important Notes:**
- Values must match the remote database provided by the stakeholder.
- Never commit `.env.development.local` to version control (it should already be in `.gitignore`).

### Step 4: Run the Setup Script — First Time Only

> **⚠ WARNING: Run `setup_and_run.sh` only once, on first-time setup.**
> Re-running it on an already-configured machine will re-install gems, re-run all migrations,
> and — if you confirm the prompts — **drop and reload the entire database schema, destroying all data.**
> For every subsequent start of the application, use `run.sh` instead (see Step 6).

From the project root:
```bash
chmod +x setup_and_run.sh
./setup_and_run.sh
```

The script will:

1. Create (or update) the Conda environment from `oyhsenv.yml`.
2. Activate the environment and install Ruby gems via Bundler.
3. Ensure MySQL client libraries are present (e.g., `mysql@8.4` on macOS, `libmysqlclient-dev` on Linux).
4. Prompt you for database credentials and create `.env.development.local`.
5. Run pending Rails migrations (best effort).
6. Optionally load the full schema from `database_dump.sql` — **requires typing YES twice** to confirm; skip this unless you are setting up a brand-new database.
7. Start the Rails server on port 3000.

If any step fails (e.g., due to limited DB permissions), the script logs a warning so you can contact the database administrator or debug.

### Step 5: (Optional) Create Admin and Test Users

There is an existing admin user in the system, you can contact the team to get the details or if you want you can create one yourself. Also, you can either create a general user using console or using the Sign Up page once the application is up.

If your environment allows creating application users, you can use the Rails console. Example users:
```bash
# From the project root, with the Conda env active
bundle exec rails console

# Create admin user
User.create!(
  name: 'Admin User',
  email: 'admin@oldyork.org',
  password: 'SecurePassword123!',
  password_confirmation: 'SecurePassword123!',
  admin: true
)

# Create regular user (optional)
User.create!(
  name: 'Research User',
  email: 'research@oldyork.org',
  password: 'ResearchPass123!',
  password_confirmation: 'ResearchPass123!',
  admin: false
)

exit
```

### Step 6: Starting the Application (Every Day After Setup)

> **Do not re-run `setup_and_run.sh` after the first setup.** It reinstalls dependencies, re-runs migrations, and can destroy your database if you confirm the schema load prompts.

Use `run.sh` for all subsequent starts:

```bash
chmod +x run.sh   # only needed once
./run.sh
```

This script safely:

1. Loads credentials from `.env.development.local`
2. Activates the existing Conda environment
3. Starts the Rails server on `http://0.0.0.0:3000`

The application will be available at: `http://localhost:3000`

---

## 4. Technology Stack Details

### 4.1. Backend Framework

- **Ruby on Rails 7.2.3:** Full-stack MVC framework
- **ActiveRecord:** ORM for database interaction (used for model definitions only)
- **Devise 4.9:** Authentication system
- **Pundit 2.3:** Authorization framework
- **mysql2 gem 0.5:** MySQL database adapter

### 4.2. Database

- **MySQL 8.4** or **MariaDB 10.11+:** Relational database
- **InnoDB Storage Engine:** ACID compliance and foreign key support
- **utf8mb4 Character Set:** Full Unicode support (includes emoji)

### 4.3. Frontend

- **ERB Templates:** Embedded Ruby for dynamic HTML
- **Vanilla JavaScript:** No frameworks for maximum CSP compliance
- **Custom CSS:** Responsive design without Bootstrap
- **Chartkick 5.0:** Data visualization library

### 4.4. Development Tools

- **Git:** Version control
- **Bundler:** Ruby dependency management
- **Conda (optional):** Environment isolation
- **DBeaver/MySQL Workbench:** Database administration

---

## 5. Environment Variables

The application uses environment variables for configuration. Create `.env.development.local`:
```bash
# Database Configuration (Required)
DB_NAME=oyhs_court_records_development
DB_USER=root
DB_PASSWORD=your_secure_password
DB_HOST=localhost
DB_PORT=3306

# Rails Configuration (Optional)
RAILS_ENV=development
RAILS_LOG_LEVEL=debug

# Application Settings (Optional)
PAGINATION_PER_PAGE=50
SESSION_SECRET=your_generated_secret_key_base
```

**Production Environment:**

For production deployment, create `.env.production.local`: (Sample)
```bash
DB_NAME=oyhs_court_records_production
DB_USER=production_user
DB_PASSWORD=strong_production_password
DB_HOST=production.database.host
DB_PORT=3306
RAILS_ENV=production
SECRET_KEY_BASE=$(rails secret)
```

**Note:** Right now for this project, we just have one database which is being used for development.

**Note:** For privacy and contractual reasons, real client data from Old York is not included in this dump. Instead,
`/oyhs court records/database dump.sql` contains the full schema (tables, constraints, triggers, stored
procedures, events) and a small set of synthetic sample records that mimic the structure of the production
data and allow the system to be evaluated.

---

## 6. Common Setup Issues and Solutions

### 6.1. Issue 1: MySQL Authentication Plugin Error

**Error:** `Authentication plugin 'mysql_native_password' cannot be loaded`

**Solution:**
```bash
# Uninstall MySQL 9.x and install MySQL 8.4
brew uninstall mysql
brew install mysql@8.4
brew link mysql@8.4 --force

# Or modify MySQL authentication, the 1st solution worked for us
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'your_password';
FLUSH PRIVILEGES;
```

### 6.2. Issue 2: Bundle Install Fails

**Error:** `Could not find gem 'mysql2'`

**Solution:**
```bash
# Install MySQL development libraries
# macOS:
brew install mysql-client

# Ubuntu/Debian:
sudo apt-get install libmysqlclient-dev

# Then retry bundle install
bundle install
```

### 6.3. Issue 3: Database Connection Refused

**Error:** `Can't connect to MySQL server on 'localhost'`

**Solution:**
```bash
# Check if MySQL is running
mysql.server status

# Start MySQL
mysql.server start

# Or using Homebrew services:
brew services start mysql@8.4
```

### 6.4. Issue 4: Permission Denied Creating Database

**Error:** `Access denied for user 'username'@'localhost'`

**Solution:**

For this project, contact the database administrator to get the proper privileges. But in case you have privilege to use GRANT, use the following SQL Command:
```sql
-- Grant necessary privileges
GRANT ALL PRIVILEGES ON oyhs_court_records_development.* TO 'username'@'localhost';
FLUSH PRIVILEGES;
```

---

## 7. Accessing the Application

After successful setup:

1. **Start the server:** `rails server`
2. **Open browser:** Navigate to `http://localhost:3000`
3. **Login:** Use the admin credentials created in Step 6 of section 1.3
4. **Explore:**
   - **Admin Dashboard:** `/admin/dashboard`
   - **People Management:** `/people`
   - **Court Cases:** `/court_cases`
   - **Research Interface:** `/research`

and so on.

---

## 8. Testing the Installation
```bash
# Run Rails console to test database connection
rails console

# Test database connectivity
ActiveRecord::Base.connection.execute("SELECT 1").first

# Test stored procedures
result = ActiveRecord::Base.connection.execute("CALL sp_GetCaseDetails(1)")
puts result.to_a

# Test stored functions
age = ActiveRecord::Base.connection.execute("SELECT fn_GetPersonAge('1950-01-01') as age").first
puts "Calculated age: #{age['age']}"

# Exit console
exit
```

---

## 9. Troubleshooting Resources

- **Rails Documentation:** https://guides.rubyonrails.org/
- **MySQL Documentation:** https://dev.mysql.com/doc/
- **Devise Wiki:** https://github.com/heartcombo/devise/wiki
- **Pundit Documentation:** https://github.com/varvet/pundit

For project-specific issues, contact the development team.

---

## LICENSE  

This project is licensed under the terms of the MIT License - see the [LICENSE](LICENSE) file for details
