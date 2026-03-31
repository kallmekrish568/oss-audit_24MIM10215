#!/bin/bash
# Script 2: FOSS Package Inspector
# Author: Krishna Shukla | Reg No: 24MIM10215
# Course: Open Source Software | Capstone Project
# Purpose: Checks if a FOSS package is installed, retrieves its version,
#          and prints a philosophy note using a case statement.

# -----------------------------------------------------------------------
# CONFIGURATION - Set the package name to inspect
# -----------------------------------------------------------------------
# On Debian/Ubuntu systems, Python 3 is typically 'python3'
# On RHEL/CentOS/Fedora systems, it may be 'python3' or 'python'
PACKAGE="python3"

echo "========================================================"
echo "        FOSS Package Inspector"
echo "========================================================"
echo ""

# -----------------------------------------------------------------------
# PACKAGE DETECTION - Use if-then-else to check if package is installed
# The approach varies by package manager (rpm vs dpkg)
# -----------------------------------------------------------------------

# Check which package manager is available on this system
if command -v rpm &>/dev/null; then
    # RPM-based system (Fedora, CentOS, RHEL)
    PKG_MANAGER="rpm"
elif command -v dpkg &>/dev/null; then
    # DEB-based system (Ubuntu, Debian)
    PKG_MANAGER="dpkg"
else
    PKG_MANAGER="unknown"
fi

echo "  Package Manager Detected: $PKG_MANAGER"
echo ""

# -----------------------------------------------------------------------
# CHECK INSTALLATION STATUS
# -----------------------------------------------------------------------
IS_INSTALLED=false

if [ "$PKG_MANAGER" = "rpm" ]; then
    # rpm -q returns exit code 0 if installed, 1 if not
    # &>/dev/null suppresses both stdout and stderr output
    if rpm -q $PACKAGE &>/dev/null; then
        IS_INSTALLED=true
        echo "  [INSTALLED] $PACKAGE is present on this system."
        echo ""
        echo "  --- Package Details (from rpm -qi) ---"
        # Pipe rpm output through grep to extract key fields only
        rpm -qi $PACKAGE | grep -E "^Version|^License|^Summary|^URL"
    else
        echo "  [NOT FOUND] $PACKAGE is NOT installed via RPM."
        echo "  To install: sudo dnf install python3"
    fi

elif [ "$PKG_MANAGER" = "dpkg" ]; then
    # dpkg -l lists packages; grep -q checks quietly (no output)
    # The '^ii' pattern matches fully installed packages
    if dpkg -l $PACKAGE 2>/dev/null | grep -q "^ii"; then
        IS_INSTALLED=true
        echo "  [INSTALLED] $PACKAGE is present on this system."
        echo ""
        echo "  --- Package Details (from dpkg -l) ---"
        # Use grep -E with pipe to extract only relevant lines
        dpkg -l $PACKAGE | grep "^ii" | awk '{print "  Name: "$2"\n  Version: "$3"\n  Description: "$5" "$6" "$7" "$8}'
    else
        echo "  [NOT FOUND] $PACKAGE is NOT installed via dpkg."
        echo "  To install: sudo apt install python3"
    fi

else
    # Neither rpm nor dpkg found — try python3 directly as fallback
    if command -v python3 &>/dev/null; then
        IS_INSTALLED=true
        echo "  [INSTALLED] python3 is available on this system."
        echo "  Version: $(python3 --version)"
    else
        echo "  [NOT FOUND] Cannot detect package manager or python3 binary."
    fi
fi

echo ""

# -----------------------------------------------------------------------
# VERSION CHECK - If installed, show the Python version directly
# -----------------------------------------------------------------------
if [ "$IS_INSTALLED" = true ]; then
    echo "  --- Runtime Version Check ---"
    if command -v python3 &>/dev/null; then
        PYTHON_VERSION=$(python3 --version 2>&1)
        echo "  Executable: $(which python3)"
        echo "  Version   : $PYTHON_VERSION"
    fi
fi

echo ""

# -----------------------------------------------------------------------
# CASE STATEMENT - Print philosophy notes for known open-source packages
# The case statement matches the package name and prints a relevant note
# -----------------------------------------------------------------------
echo "  --- Open Source Philosophy Note ---"

case $PACKAGE in
    python3|python)
        echo "  Python: Born from Guido van Rossum's desire for a language"
        echo "  that prioritised readability and community over corporate control."
        echo "  It is governed by the Python Software Foundation — a non-profit"
        echo "  that ensures Python remains free for everyone, forever."
        ;;
    httpd|apache2)
        echo "  Apache: The web server that built the open internet. Born in 1995"
        echo "  from a collection of patches, its name reflects its patchwork origin."
        ;;
    mysql|mariadb)
        echo "  MySQL/MariaDB: Open source at the heart of millions of applications."
        echo "  MariaDB forked from MySQL to preserve community control after Oracle."
        ;;
    vlc)
        echo "  VLC: Built by students in Paris who needed to stream video across"
        echo "  their campus network. Open source made adaptation possible."
        ;;
    firefox)
        echo "  Firefox: A non-profit fighting for an open web in a world of"
        echo "  corporate browsers. Born from the Mozilla project's belief in choice."
        ;;
    git)
        echo "  Git: Linus Torvalds built this when proprietary version control"
        echo "  failed him. Freedom from vendor lock-in, written in two weeks."
        ;;
    *)
        # Wildcard match: catches any package not explicitly listed above
        echo "  $PACKAGE: An open-source tool contributing to the ecosystem"
        echo "  of freely shared knowledge and collaborative development."
        ;;
esac

echo ""
echo "========================================================"
