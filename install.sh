#!/usr/bin/env bash
#
# VoltAgent Development Tools Installer
# Installs VoltAgent marketplace, plugins, and custom skills for Claude CLI
#
# Usage: ./install.sh [OPTIONS]
#   --yes        Non-interactive mode (auto-confirm all prompts)
#   --dry-run    Preview changes without making them
#   --verbose    Show detailed output
#   --help       Show this help message
#

set -euo pipefail

# ============================================================================
# CONFIGURATION
# ============================================================================

readonly MARKETPLACE_NAME="VoltAgent/awesome-claude-code-subagents"
readonly PLUGINS=(
    "voltagent-core-dev"
    "voltagent-dev-exp"
    "voltagent-infra"
    "voltagent-lang"
    "voltagent-meta"
    "voltagent-qa-sec"
)

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SKILLS_SOURCE_DIR="${SCRIPT_DIR}/skills"
readonly CLAUDE_DIR="${HOME}/.claude"
readonly SKILLS_TARGET_DIR="${CLAUDE_DIR}/skills"
readonly BACKUP_DIR="${CLAUDE_DIR}/backups"

# ============================================================================
# COLOR & SYMBOL DEFINITIONS
# ============================================================================

# Check if terminal supports colors
if [[ -t 1 ]] && command -v tput >/dev/null 2>&1; then
    readonly COLOR_GREEN=$(tput setaf 2)
    readonly COLOR_YELLOW=$(tput setaf 3)
    readonly COLOR_RED=$(tput setaf 1)
    readonly COLOR_BLUE=$(tput setaf 4)
    readonly COLOR_CYAN=$(tput setaf 6)
    readonly COLOR_RESET=$(tput sgr0)
    readonly BOLD=$(tput bold)
else
    readonly COLOR_GREEN=""
    readonly COLOR_YELLOW=""
    readonly COLOR_RED=""
    readonly COLOR_BLUE=""
    readonly COLOR_CYAN=""
    readonly COLOR_RESET=""
    readonly BOLD=""
fi

readonly SYMBOL_SUCCESS="${COLOR_GREEN}✓${COLOR_RESET}"
readonly SYMBOL_WARNING="${COLOR_YELLOW}⚠${COLOR_RESET}"
readonly SYMBOL_ERROR="${COLOR_RED}✗${COLOR_RESET}"
readonly SYMBOL_INFO="${COLOR_BLUE}ℹ${COLOR_RESET}"
readonly SYMBOL_ARROW="${COLOR_CYAN}→${COLOR_RESET}"

# ============================================================================
# GLOBAL STATE
# ============================================================================

FLAG_YES=false
FLAG_DRY_RUN=false
FLAG_VERBOSE=false

TOTAL_STEPS=8
CURRENT_STEP=0

# Tracking installation results
declare -a INSTALLED_PLUGINS=()
declare -a SKIPPED_PLUGINS=()
declare -a FAILED_PLUGINS=()
declare -a INSTALLED_SKILLS=()
declare -a SKIPPED_SKILLS=()
BACKUP_PATH=""

# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

# Print progress indicator
progress() {
    CURRENT_STEP=$((CURRENT_STEP + 1))
    echo ""
    echo "${BOLD}${COLOR_CYAN}[${CURRENT_STEP}/${TOTAL_STEPS}]${COLOR_RESET} $*"
}

# Log informational message
log_info() {
    echo "${SYMBOL_INFO} $*"
}

# Log success message
log_success() {
    echo "${SYMBOL_SUCCESS} $*"
}

# Log warning message
log_warning() {
    echo "${SYMBOL_WARNING} $*" >&2
}

# Log error message
log_error() {
    echo "${SYMBOL_ERROR} $*" >&2
}

# Log verbose message (only shown with --verbose)
log_verbose() {
    if [[ "${FLAG_VERBOSE}" == "true" ]]; then
        echo "  ${SYMBOL_ARROW} $*"
    fi
}

# Confirm action with user (skipped in --yes mode)
confirm() {
    local prompt="$1"

    if [[ "${FLAG_YES}" == "true" ]]; then
        log_verbose "Auto-confirming: ${prompt}"
        return 0
    fi

    echo -n "${prompt} [y/N] "
    read -r response
    case "${response}" in
        [yY][eE][sS]|[yY])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Execute command (or just print in dry-run mode)
execute() {
    local description="$1"
    shift

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "  ${SYMBOL_ARROW} Would execute: $*"
        return 0
    fi

    log_verbose "Executing: $*"

    if [[ "${FLAG_VERBOSE}" == "true" ]]; then
        "$@"
    else
        "$@" >/dev/null 2>&1
    fi
}

# Show help message
show_help() {
    cat <<EOF
${BOLD}VoltAgent Development Tools Installer${COLOR_RESET}

Installs VoltAgent marketplace, plugins, and custom skills for Claude CLI.

${BOLD}USAGE:${COLOR_RESET}
    ./install.sh [OPTIONS]

${BOLD}OPTIONS:${COLOR_RESET}
    --yes        Non-interactive mode (auto-confirm all prompts)
    --dry-run    Preview changes without making them
    --verbose    Show detailed output
    --help       Show this help message

${BOLD}WHAT IT INSTALLS:${COLOR_RESET}
    1. VoltAgent marketplace: ${MARKETPLACE_NAME}
    2. VoltAgent plugins:
$(for plugin in "${PLUGINS[@]}"; do echo "       - ${plugin}"; done)
    3. Custom skills from: ${SKILLS_SOURCE_DIR}

${BOLD}EXAMPLES:${COLOR_RESET}
    # Interactive installation with prompts
    ./install.sh

    # Non-interactive installation
    ./install.sh --yes

    # Preview what would be installed
    ./install.sh --dry-run

    # Verbose mode with detailed output
    ./install.sh --verbose --yes

${BOLD}NOTES:${COLOR_RESET}
    - Safe to run multiple times (idempotent)
    - Existing skills are backed up before overwriting
    - Backups stored in: ${BACKUP_DIR}

EOF
    exit 0
}

# ============================================================================
# PRE-FLIGHT CHECKS
# ============================================================================

check_prerequisites() {
    progress "Checking prerequisites"

    local errors=0

    # Check if Claude CLI is installed
    if ! command -v claude >/dev/null 2>&1; then
        log_error "Claude CLI not found. Please install it first."
        log_error "Visit: https://claude.ai/download"
        errors=$((errors + 1))
    else
        log_success "Claude CLI found"
        local claude_version
        claude_version=$(claude --version 2>&1 || echo "unknown")
        log_verbose "Claude version: ${claude_version}"
    fi

    # Check if source skills directory exists
    if [[ ! -d "${SKILLS_SOURCE_DIR}" ]]; then
        log_error "Skills source directory not found: ${SKILLS_SOURCE_DIR}"
        log_error "Please ensure you're running this script from the correct directory."
        errors=$((errors + 1))
    else
        log_success "Skills source directory found"
        local skill_dir_count
        local skill_file_count
        skill_dir_count=$(find "${SKILLS_SOURCE_DIR}" -mindepth 1 -maxdepth 1 -type d -exec test -f "{}/SKILL.md" \; -print 2>/dev/null | wc -l | tr -d ' ')
        skill_file_count=$(find "${SKILLS_SOURCE_DIR}" -mindepth 1 -maxdepth 1 -type f -name "*.md" 2>/dev/null | wc -l | tr -d ' ')
        log_verbose "Found ${skill_dir_count} skill directory(ies) and ${skill_file_count} standalone skill file(s)"
    fi

    # Check write permissions for Claude directory
    if [[ ! -w "${HOME}" ]]; then
        log_error "No write permission for home directory: ${HOME}"
        errors=$((errors + 1))
    else
        log_success "Write permissions verified"
    fi

    # Create Claude directories if they don't exist
    if [[ "${FLAG_DRY_RUN}" == "false" ]]; then
        mkdir -p "${CLAUDE_DIR}" "${SKILLS_TARGET_DIR}" "${BACKUP_DIR}"
        log_verbose "Ensured Claude directories exist"
    fi

    if [[ ${errors} -gt 0 ]]; then
        log_error "Pre-flight checks failed with ${errors} error(s)"
        exit 1
    fi

    log_success "All pre-flight checks passed"
}

# ============================================================================
# MARKETPLACE INSTALLATION
# ============================================================================

check_marketplace_installed() {
    local marketplace_list

    if ! marketplace_list=$(claude plugin marketplace list 2>&1); then
        log_verbose "Could not get marketplace list"
        return 1
    fi

    if echo "${marketplace_list}" | grep -q "${MARKETPLACE_NAME}"; then
        return 0
    fi

    return 1
}

install_marketplace() {
    progress "Installing VoltAgent marketplace"

    if check_marketplace_installed; then
        log_success "Marketplace already installed: ${MARKETPLACE_NAME}"
        return 0
    fi

    log_info "Installing marketplace: ${MARKETPLACE_NAME}"

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "  ${SYMBOL_ARROW} Would execute: claude plugin marketplace add ${MARKETPLACE_NAME}"
        return 0
    fi

    if execute "Add marketplace" claude plugin marketplace add "${MARKETPLACE_NAME}"; then
        log_success "Marketplace installed successfully"
    else
        log_error "Failed to install marketplace: ${MARKETPLACE_NAME}"
        log_error "Please check your network connection and try again."
        return 1
    fi
}

# ============================================================================
# PLUGIN INSTALLATION
# ============================================================================

check_plugin_installed() {
    local plugin_name="$1"
    local plugin_list

    if ! plugin_list=$(claude plugin list 2>&1); then
        log_verbose "Could not get plugin list"
        return 1
    fi

    if echo "${plugin_list}" | grep -q "${plugin_name}"; then
        return 0
    fi

    return 1
}

install_single_plugin() {
    local plugin_name="$1"

    if check_plugin_installed "${plugin_name}"; then
        log_success "Already installed: ${plugin_name}"
        SKIPPED_PLUGINS+=("${plugin_name}")
        return 0
    fi

    log_info "Installing plugin: ${plugin_name}"

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "  ${SYMBOL_ARROW} Would execute: claude plugin install ${plugin_name}"
        INSTALLED_PLUGINS+=("${plugin_name}")
        return 0
    fi

    if execute "Install plugin" claude plugin install "${plugin_name}"; then
        log_success "Installed: ${plugin_name}"
        INSTALLED_PLUGINS+=("${plugin_name}")
        return 0
    else
        log_error "Failed to install: ${plugin_name}"
        FAILED_PLUGINS+=("${plugin_name}")
        return 1
    fi
}

install_plugins() {
    progress "Installing VoltAgent plugins"

    log_info "Installing ${#PLUGINS[@]} plugins..."

    for plugin in "${PLUGINS[@]}"; do
        install_single_plugin "${plugin}" || true
    done

    local installed_count=${#INSTALLED_PLUGINS[@]}
    local skipped_count=${#SKIPPED_PLUGINS[@]}
    local failed_count=${#FAILED_PLUGINS[@]}

    echo ""
    if [[ ${installed_count} -gt 0 ]]; then
        log_success "Installed ${installed_count} new plugin(s)"
    fi
    if [[ ${skipped_count} -gt 0 ]]; then
        log_info "Skipped ${skipped_count} already-installed plugin(s)"
    fi
    if [[ ${failed_count} -gt 0 ]]; then
        log_warning "Failed to install ${failed_count} plugin(s)"
    fi
}

# ============================================================================
# SKILLS INSTALLATION
# ============================================================================

create_backup() {
    progress "Creating backup of existing skills"

    # Check if target directory exists and has content
    if [[ ! -d "${SKILLS_TARGET_DIR}" ]] || [[ -z "$(ls -A "${SKILLS_TARGET_DIR}" 2>/dev/null)" ]]; then
        log_info "No existing skills to backup"
        return 0
    fi

    local timestamp
    timestamp=$(date +"%Y%m%d-%H%M%S")
    BACKUP_PATH="${BACKUP_DIR}/skills-backup-${timestamp}"

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "  ${SYMBOL_ARROW} Would create backup: ${BACKUP_PATH}"
        return 0
    fi

    log_info "Creating backup at: ${BACKUP_PATH}"

    if mkdir -p "${BACKUP_PATH}" && cp -R "${SKILLS_TARGET_DIR}"/* "${BACKUP_PATH}"/; then
        log_success "Backup created successfully"
        log_verbose "Backup location: ${BACKUP_PATH}"
    else
        log_warning "Failed to create backup (continuing anyway)"
        BACKUP_PATH=""
    fi
}

install_skills() {
    progress "Installing custom skills"

    # Find skill directories (directories containing SKILL.md)
    local skill_dirs=()
    while IFS= read -r -d '' skill_dir; do
        skill_dirs+=("${skill_dir}")
    done < <(find "${SKILLS_SOURCE_DIR}" -mindepth 1 -maxdepth 1 -type d -exec test -f "{}/SKILL.md" \; -print0 2>/dev/null || true)

    # Find standalone .md files in the skills root directory
    local standalone_files=()
    while IFS= read -r -d '' skill_file; do
        standalone_files+=("${skill_file}")
    done < <(find "${SKILLS_SOURCE_DIR}" -mindepth 1 -maxdepth 1 -type f -name "*.md" -print0 2>/dev/null || true)

    local total_count=$((${#skill_dirs[@]} + ${#standalone_files[@]}))

    if [[ ${total_count} -eq 0 ]]; then
        log_warning "No skills found in ${SKILLS_SOURCE_DIR}"
        return 0
    fi

    log_info "Found ${#skill_dirs[@]} skill directory(ies) and ${#standalone_files[@]} standalone skill file(s)"

    # Install skill directories
    for skill_dir in "${skill_dirs[@]}"; do
        local skill_name
        skill_name=$(basename "${skill_dir}")
        local target_dir="${SKILLS_TARGET_DIR}/${skill_name}"

        # Check if directory needs updating (compare SKILL.md files)
        local needs_update=true
        if [[ -d "${target_dir}" ]] && [[ -f "${target_dir}/SKILL.md" ]] && [[ -f "${skill_dir}/SKILL.md" ]]; then
            if cmp -s "${skill_dir}/SKILL.md" "${target_dir}/SKILL.md"; then
                # Also check if all files in source exist in target with same content
                local files_match=true
                while IFS= read -r -d '' src_file; do
                    local rel_path="${src_file#${skill_dir}/}"
                    local tgt_file="${target_dir}/${rel_path}"
                    if [[ ! -f "${tgt_file}" ]] || ! cmp -s "${src_file}" "${tgt_file}"; then
                        files_match=false
                        break
                    fi
                done < <(find "${skill_dir}" -type f -print0)

                if [[ "${files_match}" == "true" ]]; then
                    needs_update=false
                fi
            fi
        fi

        if [[ "${needs_update}" == "false" ]]; then
            log_success "Up to date: ${skill_name}/ (directory)"
            SKIPPED_SKILLS+=("${skill_name}/ (directory)")
            continue
        fi

        if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
            echo "  ${SYMBOL_ARROW} Would copy directory: ${skill_name}/"
            INSTALLED_SKILLS+=("${skill_name}/ (directory)")
            continue
        fi

        # Create target directory and copy all contents
        if mkdir -p "${target_dir}" && rsync -a --delete "${skill_dir}/" "${target_dir}/"; then
            log_success "Installed: ${skill_name}/ (directory)"
            INSTALLED_SKILLS+=("${skill_name}/ (directory)")
        else
            log_error "Failed to install directory: ${skill_name}/"
        fi
    done

    # Install standalone skill files
    for skill_file in "${standalone_files[@]}"; do
        local skill_name
        skill_name=$(basename "${skill_file}")
        local target_file="${SKILLS_TARGET_DIR}/${skill_name}"

        # Check if file already exists and is identical
        if [[ -f "${target_file}" ]] && cmp -s "${skill_file}" "${target_file}"; then
            log_success "Up to date: ${skill_name}"
            SKIPPED_SKILLS+=("${skill_name}")
            continue
        fi

        if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
            echo "  ${SYMBOL_ARROW} Would copy: ${skill_name}"
            INSTALLED_SKILLS+=("${skill_name}")
            continue
        fi

        if cp "${skill_file}" "${target_file}"; then
            log_success "Installed: ${skill_name}"
            INSTALLED_SKILLS+=("${skill_name}")
        else
            log_error "Failed to install: ${skill_name}"
        fi
    done

    echo ""
    local installed_count=${#INSTALLED_SKILLS[@]}
    local skipped_count=${#SKIPPED_SKILLS[@]}

    if [[ ${installed_count} -gt 0 ]]; then
        log_success "Installed ${installed_count} skill(s)"
    fi
    if [[ ${skipped_count} -gt 0 ]]; then
        log_info "Skipped ${skipped_count} up-to-date skill(s)"
    fi
}

# ============================================================================
# VALIDATION
# ============================================================================

validate_installation() {
    progress "Validating installation"

    local validation_errors=0

    # Validate marketplace
    if check_marketplace_installed; then
        log_success "Marketplace validated: ${MARKETPLACE_NAME}"
    else
        log_warning "Could not validate marketplace installation"
        ((validation_errors++))
    fi

    # Validate plugins
    local validated_plugins=0
    for plugin in "${PLUGINS[@]}"; do
        if check_plugin_installed "${plugin}"; then
            validated_plugins=$((validated_plugins + 1))
            log_verbose "Plugin validated: ${plugin}"
        else
            log_warning "Could not validate plugin: ${plugin}"
            validation_errors=$((validation_errors + 1))
        fi
    done

    if [[ ${validated_plugins} -eq ${#PLUGINS[@]} ]]; then
        log_success "All ${validated_plugins} plugins validated"
    else
        log_warning "Only ${validated_plugins}/${#PLUGINS[@]} plugins validated"
    fi

    # Validate skills
    local validated_skills=0
    for skill in "${INSTALLED_SKILLS[@]}"; do
        # Remove " (directory)" suffix if present for validation
        local skill_clean="${skill% (directory)}"
        local target_path="${SKILLS_TARGET_DIR}/${skill_clean}"

        # Check if it's a directory or file
        if [[ -d "${target_path}" ]] || [[ -f "${target_path}" ]]; then
            validated_skills=$((validated_skills + 1))
        fi
    done

    if [[ ${#INSTALLED_SKILLS[@]} -gt 0 ]]; then
        if [[ ${validated_skills} -eq ${#INSTALLED_SKILLS[@]} ]]; then
            log_success "All ${validated_skills} skills validated"
        else
            log_warning "Only ${validated_skills}/${#INSTALLED_SKILLS[@]} skills validated"
            validation_errors=$((validation_errors + 1))
        fi
    fi

    if [[ ${validation_errors} -eq 0 ]]; then
        log_success "Installation validated successfully"
    else
        log_warning "Validation completed with ${validation_errors} warning(s)"
    fi
}

# ============================================================================
# SUMMARY
# ============================================================================

show_summary() {
    progress "Installation Summary"

    echo ""
    echo "${BOLD}${COLOR_CYAN}═══════════════════════════════════════════════════════════${COLOR_RESET}"
    echo "${BOLD}                    INSTALLATION COMPLETE                      ${COLOR_RESET}"
    echo "${BOLD}${COLOR_CYAN}═══════════════════════════════════════════════════════════${COLOR_RESET}"
    echo ""

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "${COLOR_YELLOW}${BOLD}DRY RUN MODE - No changes were made${COLOR_RESET}"
        echo ""
    fi

    # Marketplace
    echo "${BOLD}Marketplace:${COLOR_RESET}"
    echo "  ${SYMBOL_SUCCESS} ${MARKETPLACE_NAME}"
    echo ""

    # Plugins
    echo "${BOLD}Plugins:${COLOR_RESET}"
    if [[ ${#INSTALLED_PLUGINS[@]} -gt 0 ]]; then
        echo "  ${COLOR_GREEN}Newly installed (${#INSTALLED_PLUGINS[@]}):${COLOR_RESET}"
        for plugin in "${INSTALLED_PLUGINS[@]}"; do
            echo "    ${SYMBOL_SUCCESS} ${plugin}"
        done
    fi
    if [[ ${#SKIPPED_PLUGINS[@]} -gt 0 ]]; then
        echo "  ${COLOR_BLUE}Already installed (${#SKIPPED_PLUGINS[@]}):${COLOR_RESET}"
        for plugin in "${SKIPPED_PLUGINS[@]}"; do
            echo "    ${SYMBOL_INFO} ${plugin}"
        done
    fi
    if [[ ${#FAILED_PLUGINS[@]} -gt 0 ]]; then
        echo "  ${COLOR_RED}Failed (${#FAILED_PLUGINS[@]}):${COLOR_RESET}"
        for plugin in "${FAILED_PLUGINS[@]}"; do
            echo "    ${SYMBOL_ERROR} ${plugin}"
        done
    fi
    echo ""

    # Skills
    echo "${BOLD}Skills:${COLOR_RESET}"
    if [[ ${#INSTALLED_SKILLS[@]} -gt 0 ]]; then
        echo "  ${COLOR_GREEN}Installed/Updated (${#INSTALLED_SKILLS[@]}):${COLOR_RESET}"
        for skill in "${INSTALLED_SKILLS[@]}"; do
            echo "    ${SYMBOL_SUCCESS} ${skill}"
        done
    fi
    if [[ ${#SKIPPED_SKILLS[@]} -gt 0 ]]; then
        echo "  ${COLOR_BLUE}Already up to date (${#SKIPPED_SKILLS[@]}):${COLOR_RESET}"
        for skill in "${SKIPPED_SKILLS[@]}"; do
            echo "    ${SYMBOL_INFO} ${skill}"
        done
    fi
    echo "  ${SYMBOL_ARROW} Skills directory: ${SKILLS_TARGET_DIR}"
    echo ""

    # Backup
    if [[ -n "${BACKUP_PATH}" ]]; then
        echo "${BOLD}Backup:${COLOR_RESET}"
        echo "  ${SYMBOL_SUCCESS} ${BACKUP_PATH}"
        echo ""
    fi

    # Next steps
    echo "${BOLD}Next Steps:${COLOR_RESET}"
    echo "  1. Verify installation: ${COLOR_CYAN}claude plugin list${COLOR_RESET}"
    echo "  2. View available skills: ${COLOR_CYAN}ls ${SKILLS_TARGET_DIR}${COLOR_RESET}"
    echo "  3. Start using VoltAgent plugins in your Claude workflows"
    echo ""

    if [[ ${#FAILED_PLUGINS[@]} -gt 0 ]]; then
        echo "${BOLD}${COLOR_YELLOW}Troubleshooting:${COLOR_RESET}"
        echo "  Some plugins failed to install. Try:"
        echo "  - Check your network connection"
        echo "  - Run: ${COLOR_CYAN}claude plugin marketplace update${COLOR_RESET}"
        echo "  - Retry installation: ${COLOR_CYAN}./install.sh --verbose${COLOR_RESET}"
        echo ""
    fi

    echo "${BOLD}${COLOR_CYAN}═══════════════════════════════════════════════════════════${COLOR_RESET}"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    # Parse command-line arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --yes|-y)
                FLAG_YES=true
                shift
                ;;
            --dry-run|--dryrun)
                FLAG_DRY_RUN=true
                shift
                ;;
            --verbose|-v)
                FLAG_VERBOSE=true
                shift
                ;;
            --help|-h)
                show_help
                ;;
            *)
                echo "Unknown option: $1"
                echo "Run './install.sh --help' for usage information."
                exit 1
                ;;
        esac
    done

    # Print header
    echo ""
    echo "${BOLD}${COLOR_CYAN}═══════════════════════════════════════════════════════════${COLOR_RESET}"
    echo "${BOLD}          VoltAgent Development Tools Installer             ${COLOR_RESET}"
    echo "${BOLD}${COLOR_CYAN}═══════════════════════════════════════════════════════════${COLOR_RESET}"
    echo ""

    if [[ "${FLAG_DRY_RUN}" == "true" ]]; then
        echo "${COLOR_YELLOW}${BOLD}Running in DRY RUN mode - no changes will be made${COLOR_RESET}"
        echo ""
    fi

    # Show what will be installed
    echo "${BOLD}This will install:${COLOR_RESET}"
    echo "  • VoltAgent marketplace"
    echo "  • ${#PLUGINS[@]} VoltAgent plugins"
    echo "  • Custom skills from ${SKILLS_SOURCE_DIR}"
    echo ""

    # Confirm before proceeding
    if ! confirm "Continue with installation?"; then
        echo ""
        log_info "Installation cancelled by user"
        exit 0
    fi

    # Execute installation steps
    check_prerequisites
    install_marketplace
    install_plugins
    create_backup
    install_skills

    # Only validate if not in dry-run mode
    if [[ "${FLAG_DRY_RUN}" == "false" ]]; then
        validate_installation
    else
        CURRENT_STEP=$((CURRENT_STEP + 1))
    fi

    show_summary

    # Exit with error if any plugins failed
    if [[ ${#FAILED_PLUGINS[@]} -gt 0 ]]; then
        exit 1
    fi

    exit 0
}

# Run main function
main "$@"
