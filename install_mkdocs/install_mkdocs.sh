#!/bin/bash

# MkDocs Installation Script with Themes, Plugins and Presets
# This script helps you set up MkDocs with various configurations

set -e

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Find the combo-docs root directory (where .cursorrules is located)
# Start from script directory and go up until we find .cursorrules
COMBO_DOCS_ROOT="$SCRIPT_DIR"
while [[ ! -f "$COMBO_DOCS_ROOT/.cursorrules" ]] && [[ "$COMBO_DOCS_ROOT" != "/" ]]; do
    COMBO_DOCS_ROOT="$(dirname "$COMBO_DOCS_ROOT")"
done

# If we found the root, change to it
if [[ -f "$COMBO_DOCS_ROOT/.cursorrules" ]]; then
    cd "$COMBO_DOCS_ROOT"
    echo "Changed working directory to: $(pwd)"
else
    echo "Warning: Could not find combo-docs root directory (.cursorrules not found)"
    echo "Continuing in current directory: $(pwd)"
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Python is installed
check_python() {
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is not installed. Please install Python 3.8 or higher."
        exit 1
    fi
    
    PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1,2)
    print_info "Found Python $PYTHON_VERSION"
}

# Check if pip is installed
check_pip() {
    if ! command -v pip3 &> /dev/null; then
        print_error "pip3 is not installed. Please install pip3."
        exit 1
    fi
    print_info "Found pip3"
}

# Install MkDocs
install_mkdocs() {
    print_info "Installing MkDocs..."
    pip3 install --upgrade pip
    pip3 install mkdocs
    print_success "MkDocs installed successfully"
}

# Theme selection menu
select_theme() {
    echo ""
    print_info "Select a theme for MkDocs:"
    echo "1) Material for MkDocs (recommended) - Modern, feature-rich theme"
    echo "2) ReadTheDocs - Classic documentation theme"
    echo "3) Bootswatch - Bootstrap-based themes"
    echo "4) Cinder - Clean and minimal theme"
    echo "5) Windmill - Dark theme with sidebar"
    echo "6) None (use default theme)"
    echo ""
    read -p "Enter your choice [1-6]: " theme_choice
    
    case $theme_choice in
        1)
            THEME="material"
            THEME_PACKAGE="mkdocs-material"
            print_info "Selected: Material for MkDocs"
            ;;
        2)
            THEME="readthedocs"
            THEME_PACKAGE="mkdocs-readthedocs-theme"
            print_info "Selected: ReadTheDocs theme"
            ;;
        3)
            THEME="bootswatch"
            THEME_PACKAGE="mkdocs-bootswatch-theme"
            print_info "Selected: Bootswatch theme"
            ;;
        4)
            THEME="cinder"
            THEME_PACKAGE="mkdocs-cinder"
            print_info "Selected: Cinder theme"
            ;;
        5)
            THEME="windmill"
            THEME_PACKAGE="mkdocs-windmill"
            print_info "Selected: Windmill theme"
            ;;
        6)
            THEME="default"
            THEME_PACKAGE=""
            print_info "Selected: Default theme"
            ;;
        *)
            print_warning "Invalid choice, using default theme"
            THEME="default"
            THEME_PACKAGE=""
            ;;
    esac
}

# Plugin selection menu
select_plugins() {
    echo ""
    print_info "Select plugins (you can choose multiple, comma-separated):"
    echo "1) search - Built-in search functionality"
    echo "2) minify - Minify HTML/CSS/JS"
    echo "3) git-revision-date-localized - Show last modified date"
    echo "4) git-committers - Show contributors"
    echo "5) awesome-pages - Enhanced navigation"
    echo "6) mkdocs-mermaid2-plugin - Mermaid diagrams support"
    echo "7) mkdocs-macros-plugin - Macros and variables"
    echo "8) mkdocs-pdf-export-plugin - PDF export"
    echo "9) mkdocs-redirects - URL redirects"
    echo "10) mkdocs-awesome-pages-plugin - Advanced page organization"
    echo "11) mkdocs-git-revision-date-plugin - Git revision dates"
    echo "12) mkdocs-print-site-plugin - Print-friendly pages"
    echo "13) mkdocs-section-index - Section index pages"
    echo "14) mkdocs-versioning - Version management"
    echo "15) All recommended plugins"
    echo "16) Skip plugins"
    echo ""
    read -p "Enter your choices (e.g., 1,3,5 or 15 for all): " plugin_choices
    
    PLUGINS=()
    PLUGIN_PACKAGES=()
    
    if [[ "$plugin_choices" == *"15"* ]]; then
        print_info "Installing all recommended plugins..."
        PLUGINS=("search" "minify" "git-revision-date-localized" "git-committers" "awesome-pages")
        PLUGIN_PACKAGES=("mkdocs-minify-plugin" "mkdocs-git-revision-date-localized-plugin" "mkdocs-git-committers-plugin" "mkdocs-awesome-pages-plugin")
    elif [[ "$plugin_choices" == *"16"* ]] || [[ -z "$plugin_choices" ]]; then
        print_info "Skipping additional plugins (using built-in search only)"
        PLUGINS=("search")
    else
        IFS=',' read -ra ADDR <<< "$plugin_choices"
        for i in "${ADDR[@]}"; do
            case $i in
                1)
                    PLUGINS+=("search")
                    ;;
                2)
                    PLUGINS+=("minify")
                    PLUGIN_PACKAGES+=("mkdocs-minify-plugin")
                    ;;
                3)
                    PLUGINS+=("git-revision-date-localized")
                    PLUGIN_PACKAGES+=("mkdocs-git-revision-date-localized-plugin")
                    ;;
                4)
                    PLUGINS+=("git-committers")
                    PLUGIN_PACKAGES+=("mkdocs-git-committers-plugin")
                    ;;
                5)
                    PLUGINS+=("awesome-pages")
                    PLUGIN_PACKAGES+=("mkdocs-awesome-pages-plugin")
                    ;;
                6)
                    PLUGINS+=("mermaid2")
                    PLUGIN_PACKAGES+=("mkdocs-mermaid2-plugin")
                    ;;
                7)
                    PLUGINS+=("macros")
                    PLUGIN_PACKAGES+=("mkdocs-macros-plugin")
                    ;;
                8)
                    PLUGINS+=("pdf-export")
                    PLUGIN_PACKAGES+=("mkdocs-pdf-export-plugin")
                    ;;
                9)
                    PLUGINS+=("redirects")
                    PLUGIN_PACKAGES+=("mkdocs-redirects")
                    ;;
                10)
                    PLUGINS+=("awesome-pages")
                    PLUGIN_PACKAGES+=("mkdocs-awesome-pages-plugin")
                    ;;
                11)
                    PLUGINS+=("git-revision-date")
                    PLUGIN_PACKAGES+=("mkdocs-git-revision-date-plugin")
                    ;;
                12)
                    PLUGINS+=("print-site")
                    PLUGIN_PACKAGES+=("mkdocs-print-site-plugin")
                    ;;
                13)
                    PLUGINS+=("section-index")
                    PLUGIN_PACKAGES+=("mkdocs-section-index")
                    ;;
                14)
                    PLUGINS+=("versioning")
                    PLUGIN_PACKAGES+=("mkdocs-versioning")
                    ;;
            esac
        done
    fi
    
    print_info "Selected plugins: ${PLUGINS[*]}"
}

# Preset selection menu
select_preset() {
    echo ""
    print_info "Select a configuration preset:"
    echo "1) Minimal - Basic setup with minimal configuration"
    echo "2) Standard - Common plugins and features"
    echo "3) Advanced - Full-featured setup with many plugins"
    echo "4) Custom - Manual configuration"
    echo ""
    read -p "Enter your choice [1-4]: " preset_choice
    
    case $preset_choice in
        1)
            PRESET="minimal"
            print_info "Selected: Minimal preset"
            ;;
        2)
            PRESET="standard"
            print_info "Selected: Standard preset"
            ;;
        3)
            PRESET="advanced"
            print_info "Selected: Advanced preset"
            ;;
        4)
            PRESET="custom"
            print_info "Selected: Custom preset"
            ;;
        *)
            print_warning "Invalid choice, using standard preset"
            PRESET="standard"
            ;;
    esac
}

# Install theme
install_theme() {
    if [[ -n "$THEME_PACKAGE" ]]; then
        print_info "Installing theme: $THEME_PACKAGE"
        pip3 install "$THEME_PACKAGE"
        print_success "Theme installed successfully"
    fi
}

# Install plugins
install_plugins() {
    if [[ ${#PLUGIN_PACKAGES[@]} -gt 0 ]]; then
        print_info "Installing plugins..."
        for package in "${PLUGIN_PACKAGES[@]}"; do
            print_info "Installing $package..."
            pip3 install "$package"
        done
        print_success "All plugins installed successfully"
    fi
}

# Generate mkdocs.yml based on preset
generate_config() {
    print_info "Generating mkdocs.yml configuration..."
    
    # Get site name and description
    read -p "Enter site name [My Project]: " site_name
    site_name=${site_name:-My Project}
    
    read -p "Enter site description [Project documentation]: " site_description
    site_description=${site_description:-Project documentation}
    
    read -p "Enter site URL (optional): " site_url
    site_url=${site_url:-}
    
    read -p "Enter repository URL (optional): " repo_url
    repo_url=${repo_url:-}
    
    # Start building mkdocs.yml
    cat > mkdocs.yml << EOF
site_name: $site_name
site_description: $site_description
EOF

    if [[ -n "$site_url" ]]; then
        echo "site_url: $site_url" >> mkdocs.yml
    fi
    
    if [[ -n "$repo_url" ]]; then
        echo "repo_url: $repo_url" >> mkdocs.yml
        echo "repo_name: $(basename $repo_url .git)" >> mkdocs.yml
    fi
    
    # Add theme configuration
    if [[ "$THEME" != "default" ]]; then
        echo "" >> mkdocs.yml
        echo "theme:" >> mkdocs.yml
        echo "  name: $THEME" >> mkdocs.yml
        
        if [[ "$THEME" == "material" ]]; then
            cat >> mkdocs.yml << EOF
  palette:
    - scheme: default
      primary: blue
      accent: blue
      toggle:
        icon: material/brightness-7
        name: Switch to dark mode
    - scheme: slate
      primary: blue
      accent: blue
      toggle:
        icon: material/brightness-4
        name: Switch to light mode
  features:
    - navigation.tabs
    - navigation.sections
    - navigation.expand
    - navigation.top
    - search.suggest
    - search.highlight
    - content.code.annotate
    - content.code.copy
EOF
        fi
    fi
    
    # Add plugins configuration
    if [[ ${#PLUGINS[@]} -gt 0 ]]; then
        echo "" >> mkdocs.yml
        echo "plugins:" >> mkdocs.yml
        for plugin in "${PLUGINS[@]}"; do
            echo "  - $plugin" >> mkdocs.yml
        done
        
        # Add plugin-specific configurations
        if [[ " ${PLUGINS[@]} " =~ " git-revision-date-localized " ]]; then
            echo "" >> mkdocs.yml
            echo "  - git-revision-date-localized:" >> mkdocs.yml
            echo "      enable_creation_date: true" >> mkdocs.yml
        fi
        
        if [[ " ${PLUGINS[@]} " =~ " git-committers " ]]; then
            echo "" >> mkdocs.yml
            echo "  - git-committers:" >> mkdocs.yml
            echo "      repository: $repo_url" >> mkdocs.yml
        fi
    fi
    
    # Add markdown extensions based on preset
    echo "" >> mkdocs.yml
    echo "markdown_extensions:" >> mkdocs.yml
    
    if [[ "$PRESET" == "minimal" ]]; then
        cat >> mkdocs.yml << EOF
  - pymdownx.highlight:
      anchor_linenums: true
  - pymdownx.inlinehilite
  - pymdownx.snippets
  - pymdownx.superfences:
      custom_fences:
        - name: mermaid
          class: mermaid
          format: !!python/name:pymdownx.superfences.fence_code_format
EOF
    elif [[ "$PRESET" == "standard" ]]; then
        cat >> mkdocs.yml << EOF
  - pymdownx.highlight:
      anchor_linenums: true
      line_spans: __span
      pygments_lang_class: true
  - pymdownx.inlinehilite
  - pymdownx.snippets
  - pymdownx.superfences:
      custom_fences:
        - name: mermaid
          class: mermaid
          format: !!python/name:pymdownx.superfences.fence_code_format
  - pymdownx.tabbed:
      alternate_style: true
  - pymdownx.tasklist:
      custom_checkbox: true
  - admonition
  - pymdownx.details
  - attr_list
  - md_in_html
EOF
    elif [[ "$PRESET" == "advanced" ]]; then
        cat >> mkdocs.yml << EOF
  - pymdownx.highlight:
      anchor_linenums: true
      line_spans: __span
      pygments_lang_class: true
  - pymdownx.inlinehilite
  - pymdownx.snippets
  - pymdownx.superfences:
      custom_fences:
        - name: mermaid
          class: mermaid
          format: !!python/name:pymdownx.superfences.fence_code_format
  - pymdownx.tabbed:
      alternate_style: true
  - pymdownx.tasklist:
      custom_checkbox: true
  - admonition
  - pymdownx.details
  - attr_list
  - md_in_html
  - toc:
      permalink: true
  - pymdownx.arithmatex:
      generic: true
  - pymdownx.betterem:
      smart_enable: all
  - pymdownx.caret
  - pymdownx.mark
  - pymdownx.tilde
EOF
    else
        cat >> mkdocs.yml << EOF
  - pymdownx.highlight
  - pymdownx.superfences
EOF
    fi
    
    # Install pymdown-extensions if needed
    if [[ "$PRESET" != "minimal" ]]; then
        print_info "Installing pymdown-extensions..."
        pip3 install pymdown-extensions
    fi
    
    print_success "Configuration file mkdocs.yml generated successfully"
}

# Create docs directory structure
create_docs_structure() {
    if [[ ! -d "docs" ]]; then
        print_info "Creating docs directory structure..."
        mkdir -p docs
        cat > docs/index.md << EOF
# Welcome to $site_name

$site_description

## Getting Started

This is your documentation homepage. Edit this file to customize it.

## Documentation Structure

- [Introduction](introduction.md)
- [Guide](guide.md)
EOF
        
        cat > docs/introduction.md << EOF
# Introduction

Welcome to the documentation!

## Overview

This documentation provides information about the project.

## Features

- Feature 1
- Feature 2
- Feature 3
EOF
        
        cat > docs/guide.md << EOF
# Guide

This is a guide section.

## Step 1

First step instructions.

## Step 2

Second step instructions.
EOF
        
        print_success "Documentation structure created"
    else
        print_warning "docs directory already exists, skipping structure creation"
    fi
}

# Create requirements.txt
create_requirements() {
    print_info "Creating requirements.txt..."
    cat > requirements.txt << EOF
mkdocs
EOF
    
    if [[ -n "$THEME_PACKAGE" ]]; then
        echo "$THEME_PACKAGE" >> requirements.txt
    fi
    
    for package in "${PLUGIN_PACKAGES[@]}"; do
        echo "$package" >> requirements.txt
    done
    
    if [[ "$PRESET" != "minimal" ]]; then
        echo "pymdown-extensions" >> requirements.txt
    fi
    
    print_success "requirements.txt created"
}

# Main installation flow
main() {
    echo ""
    print_info "=== MkDocs Installation Script ==="
    echo ""
    
    check_python
    check_pip
    
    if ! command -v mkdocs &> /dev/null; then
        install_mkdocs
    else
        print_info "MkDocs is already installed"
    fi
    
    select_theme
    select_plugins
    select_preset
    
    install_theme
    install_plugins
    
    generate_config
    create_docs_structure
    create_requirements
    
    echo ""
    print_success "=== Installation Complete ==="
    echo ""
    print_info "Next steps:"
    echo "  1. Review and edit mkdocs.yml if needed"
    echo "  2. Edit documentation files in the docs/ directory"
    echo "  3. Run 'mkdocs serve' to preview your documentation"
    echo "  4. Run 'mkdocs build' to build static site"
    echo ""
    print_info "To install dependencies later, run: pip3 install -r requirements.txt"
    echo ""
}

# Run main function
main

