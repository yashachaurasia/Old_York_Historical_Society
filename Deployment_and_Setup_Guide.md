# Old York Historical Society – Court Records App  
## Deployment & Setup Guide (End to End)

This document explains how to **set up, configure, and run** the Old York Court Records Rails application on a new machine using:

- Conda environment defined in `oyhsenv.yml`
- A **remote MySQL database** hosted by the stakeholder
- The helper script `setup_and_run.sh`

---

## 1. Prerequisites

### 1.1 Required accounts / credentials

You must have:

- A **MySQL database** already created on the stakeholder’s server.
- A **username + password** with permissions to:
  - Connect from your machine
  - `SELECT/INSERT/UPDATE/DELETE` on the schema
  - (Optionally) `CREATE TABLE` / `ALTER TABLE` if you want Rails to run migrations

From the stakeholder you need:

- `DB_HOST` – e.g. `db.stakeholder-host.com`
- `DB_PORT` – usually `3306`
- `DB_NAME` – database name (e.g. `oyhs_court_records`)
- `DB_USER` – your MySQL username
- `DB_PASSWORD` – your MySQL password

---

### 1.2 Required tools on your machine

#### On macOS

- **Homebrew**

  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```

- **Conda** (Miniconda / Anaconda / Miniforge)

  ```bash
  conda --version
  ```

- **Git**

  ```bash
  git --version
  ```

You do **not** need to manually install Ruby or MySQL beyond what the script and Conda handle.

#### On Linux (Debian/Ubuntu-like)

- `conda` (optional but recommended)
- `git`
- Ability to `sudo apt-get install` packages

---

## 2. Clone the project

Open a terminal and run:

```bash
git clone <YOUR_REPO_URL> oyhs_court_records
cd oyhs_court_records
```

You should now see files like:

- `Gemfile`
- `oyhsenv.yml`
- `setup_and_run.sh`
- `config/database.yml`
- `db/schema.rb`
- `app/` (Rails app code)

---

## 3. Place and enable the scripts

Both scripts should be in the **project root**, at the same level as `Gemfile` and `oyhsenv.yml`:

```text
oyhs_court_records/
├── app/
├── bin/
├── config/
├── db/
├── oyhsenv.yml
├── Gemfile
├── Gemfile.lock
├── setup_and_run.sh   👈 first-time setup only
├── run.sh             👈 use this every day after setup
└── ...
```

Make both scripts executable:

```bash
chmod +x setup_and_run.sh run.sh
```

Commit both scripts to the repo so others can use them.

---

## 4. Run the full setup — First Time Only

> **⚠ WARNING: Run `setup_and_run.sh` only once, on first-time setup.**
> Re-running it on an already-configured machine will reinstall gems, re-run all migrations,
> and — if you confirm the prompts — **drop and reload the entire database schema, destroying all existing data.**
> For every subsequent start of the application, use `run.sh` instead (see §7.2).

Execute:

```bash
./setup_and_run.sh
```

---

## 5. What the script does

### 5.1 Detect OS & install MySQL client/libs

#### On macOS

- Uses **Homebrew**.
- Detects any existing `mysql` 9.x installation (which removed the `mysql_native_password` plugin used by the `mysql2` gem).
- Optionally offers to uninstall `mysql@9.x`.
- Installs **`mysql@8.4`**.
- Symlinks `/opt/homebrew/opt/mysql` to `/opt/homebrew/opt/mysql@8.4` if needed.
- Adds `/opt/homebrew/opt/mysql@8.4/bin` to `PATH` for this script run.

#### On Linux (Debian/Ubuntu)

Installs:

```bash
sudo apt-get update
sudo apt-get install --no-install-recommends -y \
  default-mysql-client default-libmysqlclient-dev
```

> Note: You are connecting to a remote MySQL server. This step is to ensure the local **client and libraries** exist so the `mysql2` gem can build and run.

---

### 5.2 Create / activate the Conda environment from `oyhsenv.yml`

The script:

1. Looks for `oyhsenv.yml` (or `oyhsenv.yaml`) in the project root.
2. Reads the `name:` from that file (e.g. `oyhs-rails`).
3. If the env does not exist, runs:

   ```bash
   conda env create -f oyhsenv.yml
   ```

4. Activates the env:

   ```bash
   conda activate <ENV_NAME>
   ```

All Ruby, Bundler, and gem commands run inside this Conda environment.

---

### 5.3 Ensure Bundler & gems are installed

Inside the activated env:

- If `bundle` is missing, the script runs:

  ```bash
  gem install bundler
  ```

- Then installs project gems:

  ```bash
  bundle check || bundle install
  ```

This installs all gems from `Gemfile` (including `rails`, `mysql2`, etc.).

---

### 5.4 Create `.env.development.local` (if missing)

If `.env.development.local` does **not** exist, the script prompts:

```text
DB_NAME (e.g., oyhs_court_records):
DB_USER:
DB_PASSWORD:
DB_HOST (e.g., stakeholder.mysql.host.com):
DB_PORT [3306]:
```

Then writes:

```env
# Rails development DB connection
DB_NAME=...
DB_USER=...
DB_PASSWORD=...
DB_HOST=...
DB_PORT=...
```

into `.env.development.local`.

It also exports these values into the current shell so Rails can use them immediately.

> `.env.development.local` is a local-only file and should normally be in `.gitignore` so credentials are not committed.

---

### 5.5 Optional connectivity check

If `mysql` client is available, the script runs:

```bash
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1;"
```

- If it succeeds, connectivity and credentials are confirmed.
- If it fails, the script logs a warning but continues (some environments may have stricter rules for direct CLI access).

---

### 5.6 Running pending migrations (best effort)

The script runs:

```bash
bundle exec rails db:migrate
```

This applies any pending Rails migrations to the remote database. If the database is locked down or already up to date, a warning is logged and the script continues.

---

### 5.7 Optional: load full schema from `database_dump.sql`

If `database_dump.sql` is present in the project root, the script will offer to load it. This step:

- **Drops and recreates all tables, views, stored procedures, triggers, and functions.**
- **Destroys all existing data** in the target database.

Because of this, the script requires you to type **`YES` twice** before proceeding:

```text
Type YES to confirm you want to load the schema: YES
Type YES again to confirm (this cannot be undone): YES
```

Typing anything other than `YES` at either prompt cancels the load safely.

> **Only use this step when setting up a brand-new, empty database.** Skip it if the database already has data or a schema in place.

---

### 5.8 Start the Rails server

Finally, the script starts the Rails server:

```bash
bundle exec rails server -b 0.0.0.0 -p 3000
```

The application is now reachable at:

> `http://localhost:3000`

Use `Ctrl + C` in the terminal to stop the server.

---

## 6. Using the application

With the server running, open:

> `http://localhost:3000`

You will see:

- A navigation bar linking to (for example):
  - People
  - Courts
  - Accusations

You have HTML forms for:

- Creating and editing **Person** records
- Creating and editing **Court** records
- Creating **Accusation** records (with validation such as uppercase and no spaces for codes, allowing `_` and `-`)

All data is persisted to the stakeholder’s remote MySQL database using the schema:

- `person`
- `court`
- `accusation`
- `courtCase`
- `judgement`
- `caseAccusation`
- `caseCitation`
- `participation`
- `relationship`

---

## 7. Stopping and restarting the application

### 7.1 Stop

To stop the app, press **Ctrl + C** in the terminal running the Rails server.

### 7.2 Restart later

On every subsequent day, use `run.sh` — **not** `setup_and_run.sh`:

```bash
cd /path/to/oyhs_court_records
./run.sh
```

This script only does three safe things:

1. Loads credentials from `.env.development.local`.
2. Activates the existing Conda environment.
3. Starts the Rails server on port 3000.

It does **not** reinstall gems, re-run migrations, or touch the database.

---

## 8. File locations and responsibilities

- **Database configuration**  
  `config/database.yml`  
  Uses:

  ```yaml
  development:
    <<: *default
    database: <%= ENV.fetch("DB_NAME") %>
    username: <%= ENV.fetch("DB_USER") %>
    password: <%= ENV.fetch("DB_PASSWORD") %>
    host:     <%= ENV.fetch("DB_HOST") %>
    port:     <%= ENV.fetch("DB_PORT", 3306) %>
  ```

- **Environment file (local only)**  
  `.env.development.local`  
  Holds DB credentials; should not be committed to Git.

- **Conda environment definition**  
  `oyhsenv.yml`  
  Defines the environment name and dependencies.

- **Schema**  
  `db/schema.rb`  
  Represents the Rails view of the MySQL schema (aligned with your SQL DDL).

- **First-time setup script**  
  `setup_and_run.sh`  
  Run once on a new machine. Installs dependencies, creates the Conda env, configures credentials, runs migrations, optionally loads the full schema, and starts the server. Do not run this again after initial setup.

- **Day-to-day start script**  
  `run.sh`  
  Use this every time you want to start the app. Activates the Conda env, loads env vars, and starts the Rails server. Safe to run repeatedly.

---

## 9. Troubleshooting

### 9.1 Authentication plugin `mysql_native_password` cannot be loaded

Error example:

```text
Authentication plugin 'mysql_native_password' cannot be loaded: dlopen(...mysql_native_password.so...)
```

Likely causes:

- Local installation of **MySQL 9.x** via Homebrew, which removed `mysql_native_password`.
- `mysql2` gem linked against the wrong MySQL libraries.

Resolution (macOS):

- Uninstall `mysql` 9.x if present:

  ```bash
  brew uninstall mysql
  ```

- Install `mysql@8.4`:

  ```bash
  brew install mysql@8.4
  ```

- Symlink:

  ```bash
  ln -s /opt/homebrew/opt/mysql@8.4 /opt/homebrew/opt/mysql
  ```

- Ensure PATH includes the correct MySQL bin directory:

  ```bash
  echo 'export PATH="/opt/homebrew/opt/mysql@8.4/bin:$PATH"' >> ~/.zshrc
  source ~/.zshrc
  ```

Then re-run:

```bash
./setup_and_run.sh
```

---

### 9.2 `KeyError: key not found: "DB_NAME"`

This means Rails could not find `ENV["DB_NAME"]`.

Check:

1. `.env.development.local` exists in the project root.
2. It contains:

   ```env
   DB_NAME=...
   DB_USER=...
   DB_PASSWORD=...
   DB_HOST=...
   DB_PORT=3306
   ```

3. You are running Rails via `./setup_and_run.sh` so the file is loaded and exported.

---

### 9.3 `mysql` works but Rails does not

If:

- `mysql -h DB_HOST -P DB_PORT -u DB_USER -p` works, but
- Rails fails to connect,

then verify:

- `config/database.yml` uses `ENV.fetch` as shown in §8.
- You are in the correct Conda environment.
- Environment variables are present. Use `run.sh` (the safe daily-start script):

  ```bash
  ./run.sh
  ```

or manually:

```bash
export $(grep -v '^#' .env.development.local | xargs)
bundle exec rails server
```

---
