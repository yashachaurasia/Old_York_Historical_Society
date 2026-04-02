#!/usr/bin/env bash
# Setup and run Old York Court Records Rails app
# Usage: ./setup_and_run.sh
set -euo pipefail

echo "=== Old York Court Records – Setup & Run ==="

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

########################################
# 0. Detect OS
########################################
OS="$(uname -s || echo 'UNKNOWN')"
echo "[INFO] Detected OS: $OS"

########################################
# 1. MySQL client / libs setup
#    (for mysql2 gem and plugin issues)
########################################

if [[ "$OS" == "Darwin" ]]; then
  echo "[INFO] macOS detected – configuring MySQL via Homebrew."

  if ! command -v brew >/dev/null 2>&1; then
    echo "[ERROR] Homebrew is not installed."
    echo "        Please install Homebrew from https://brew.sh and re-run this script."
    exit 1
  fi

  # Check if mysql 9.x is installed (the version that caused plugin issues)
  if brew list --versions mysql >/dev/null 2>&1; then
    MYSQL_VER="$(brew list --versions mysql | awk '{print $2}')"
    echo "[INFO] Homebrew mysql installed: version $MYSQL_VER"

    if [[ "$MYSQL_VER" == 9.* ]]; then
      echo "[WARN] mysql@$MYSQL_VER is installed. This version removed the mysql_native_password plugin"
      echo "      which caused Rails/mysql2 to fail with plugin load errors."
      read -rp "Do you want to uninstall mysql@$MYSQL_VER now? [y/N]: " UNINSTALL_MYSQL
      if [[ "${UNINSTALL_MYSQL:-N}" =~ ^[Yy]$ ]]; then
        brew uninstall mysql
      else
        echo "[WARN] Leaving mysql@$MYSQL_VER installed. You may still see mysql_native_password errors."
      fi
    fi
  fi

  # Ensure mysql@8.4 is installed (has mysql_native_password plugin)
  if brew list --versions mysql@8.4 >/dev/null 2>&1; then
    echo "[OK] mysql@8.4 already installed."
  else
    echo "[INFO] Installing mysql@8.4 via Homebrew..."
    brew install mysql@8.4
  fi

  # Symlink so /opt/homebrew/opt/mysql points to mysql@8.4 if nothing exists
  if [ -d "/opt/homebrew/opt/mysql@8.4" ]; then
    if [ -L "/opt/homebrew/opt/mysql" ] || [ -d "/opt/homebrew/opt/mysql" ]; then
      echo "[INFO] /opt/homebrew/opt/mysql already exists – leaving it as-is."
    else
      echo "[INFO] Creating symlink /opt/homebrew/opt/mysql -> mysql@8.4"
      ln -s /opt/homebrew/opt/mysql@8.4 /opt/homebrew/opt/mysql
    fi
  fi

  # Optional: prepend mysql@8.4 bin to PATH for this script run
  export PATH="/opt/homebrew/opt/mysql@8.4/bin:$PATH"

elif [[ "$OS" == "Linux" ]]; then
  echo "[INFO] Linux detected – attempting to install MySQL client/libs via apt (Debian/Ubuntu-style)."

  if command -v apt-get >/dev/null 2>&1; then
    echo "[INFO] Using apt-get to install MySQL client and dev libraries..."
    sudo apt-get update
    sudo apt-get install --no-install-recommends -y \
      default-mysql-client default-libmysqlclient-dev
  else
    echo "[WARN] apt-get not found. If you're on a non-Debian Linux,"
    echo "      please install MySQL client and libmysqlclient-dev manually."
  fi
else
  echo "[WARN] Unsupported OS for automatic MySQL setup."
  echo "      Please install a MySQL client and dev libraries manually."
fi

########################################
# 2. Conda environment using oyhsenv.yml
########################################

if command -v conda >/dev/null 2>&1; then
  echo "[INFO] Conda detected."

  if [ ! -f "oyhsenv.yml" ] && [ ! -f "oyhsenv.yaml" ]; then
    echo "[ERROR] oyhsenv.yml (or .yaml) not found in project root."
    echo "        Please add your conda env file and re-run."
    exit 1
  fi

  # Pick the actual file
  if [ -f "oyhsenv.yml" ]; then
    CONDA_ENV_FILE="oyhsenv.yml"
  else
    CONDA_ENV_FILE="oyhsenv.yaml"
  fi

  # Extract env name from oyhsenv.yml (line starting with 'name:')
  ENV_NAME="$(awk '/^name:/ {print $2; exit}' "$CONDA_ENV_FILE")"

  if [ -z "${ENV_NAME:-}" ]; then
    echo "[ERROR] Could not parse 'name:' from $CONDA_ENV_FILE"
    exit 1
  fi

  echo "[INFO] Conda env file: $CONDA_ENV_FILE (name: $ENV_NAME)"

  # conda-forge activate/deactivate scripts reference uninitialized variables,
  # so disable nounset for all conda operations.
  set +u

  # Enable conda in this non-interactive shell
  eval "$(conda shell.bash hook)" || true

  # Check if env exists
  if conda env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
    echo "[INFO] Conda env '$ENV_NAME' already exists."
  else
    echo "[INFO] Creating conda env '$ENV_NAME' from $CONDA_ENV_FILE..."
    conda env create -f "$CONDA_ENV_FILE"
  fi

  echo "[INFO] Activating conda env '$ENV_NAME'..."
  conda activate "$ENV_NAME"
  set -u
  echo "[OK] Activated conda env '$ENV_NAME'"

  # Prepend conda env bin to PATH so its ruby/gem/bundle shadow system Ruby
  CONDA_ENV_BIN="$(conda info --base)/envs/$ENV_NAME/bin"
  export PATH="$CONDA_ENV_BIN:$PATH"
  echo "[INFO] Ruby in use: $(which ruby) ($(ruby -v))"

else
  echo "[WARN] Conda not found. Using system Ruby/Gems."
  echo "       (If things fail, install Ruby 3.1+ and Bundler manually.)"
fi

########################################
# 3. Ensure Bundler is available
########################################
if gem list bundler -i >/dev/null 2>&1; then
  echo "[INFO] Bundler already available: $(which bundle)"
else
  echo "[INFO] Bundler not found, installing via 'gem install bundler'..."
  gem install bundler
fi

########################################
# 4. Install project gems
########################################
echo "[INFO] Checking if gems are installed (bundle check)..."
if bundle check >/dev/null 2>&1; then
  echo "[OK] All required gems are already installed."
else
  echo "[INFO] Running bundle install..."
  bundle install
fi

########################################
# 5. Ensure .env.development.local exists
########################################
ENV_FILE=".env.development.local"
if [ -f "$ENV_FILE" ]; then
  echo "[OK] $ENV_FILE already exists."
else
  echo "[WARN] $ENV_FILE not found."
  echo "We will create one now. Enter your database connection details."
  echo "These should match the stakeholder's remote MySQL server."

  read -rp "DB_NAME (e.g., oyhs_court_records): " DB_NAME
  read -rp "DB_USER: " DB_USER
  read -srp "DB_PASSWORD: " DB_PASSWORD
  echo
  read -rp "DB_HOST (e.g., stakeholder.mysql.host.com): " DB_HOST
  read -rp "DB_PORT [3306]: " DB_PORT_INPUT
  DB_PORT="${DB_PORT_INPUT:-3306}"

  cat > "$ENV_FILE" <<EOF
# Rails development DB connection
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
EOF

  echo "[OK] Created $ENV_FILE"
fi

# Export env vars for this shell so Rails sees them even if dotenv isn't loaded yet
export $(grep -v '^#' "$ENV_FILE" | xargs) || true

########################################
# 6. Optional: check remote MySQL connectivity
########################################
echo "[INFO] Checking MySQL connectivity (simple ping)..."
if command -v mysql >/dev/null 2>&1; then
  if mysql -h "${DB_HOST:-127.0.0.1}" -P "${DB_PORT:-3306}" -u "${DB_USER:-root}" -p"${DB_PASSWORD:-}" -e "SELECT 1;" >/dev/null 2>&1; then
    echo "[OK] MySQL connection check succeeded."
  else
    echo "[WARN] MySQL connection check failed."
    echo "      This may be due to firewall, wrong credentials, or server config."
    echo "      Continuing anyway – Rails may still be able to connect if config differs."
  fi
else
  echo "[WARN] 'mysql' client not installed; skipping direct connectivity check."
fi

########################################
# 7. Run migrations (best effort)
########################################
echo "[INFO] Running: rails db:migrate (if there are pending migrations)..."
if bundle exec rails db:migrate 2>/tmp/db_migrate.log; then
  echo "[OK] db:migrate completed or no migrations to run."
else
  echo "[WARN] db:migrate failed. See /tmp/db_migrate.log if that matters."
fi

########################################
# 7b. Optional: load schema from database_dump.sql
########################################
if [ -f "database_dump.sql" ]; then
  echo
  echo "========================================================"
  echo "[WARNING] Schema load from database_dump.sql"
  echo "  This will DROP and RECREATE all tables, views,"
  echo "  stored procedures, triggers, and functions."
  echo "  ALL EXISTING DATA WILL BE LOST."
  echo "========================================================"
  read -rp "  Type YES to confirm you want to load the schema: " CONFIRM1
  if [ "${CONFIRM1}" = "YES" ]; then
    read -rp "  Type YES again to confirm (this cannot be undone): " CONFIRM2
    if [ "${CONFIRM2}" = "YES" ]; then
      echo "[INFO] Loading database_dump.sql into ${DB_HOST:-127.0.0.1}/${DB_NAME}..."
      if mysql -h "${DB_HOST:-127.0.0.1}" -P "${DB_PORT:-3306}" \
               -u "${DB_USER:-root}" -p"${DB_PASSWORD:-}" \
               "${DB_NAME}" < database_dump.sql; then
        echo "[OK] Schema loaded successfully."
      else
        echo "[ERROR] Schema load failed. Check your credentials and database_dump.sql."
        exit 1
      fi
    else
      echo "[INFO] Schema load cancelled (second confirmation not given)."
    fi
  else
    echo "[INFO] Schema load skipped."
  fi
else
  echo "[INFO] No database_dump.sql found – skipping schema load."
fi

########################################
# 8. Start Rails server
########################################
echo
echo "==============================================="
echo "[INFO] Starting Rails server on http://localhost:3000"
echo "      Press CTRL+C to stop the server."
echo "==============================================="
echo

bundle exec rails server -b 0.0.0.0 -p 3000