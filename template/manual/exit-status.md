# EXIT STATUS

**0**
:   Success, no findings.

**70**
:   A variable the program reads is not set. The run stops before anything
    is assumed in its place and names the variable; for a database that
    lacks a setting of its profile, **vpn-switch environment init** installs
    it.

**non-zero**
:   For **validate**: critical findings detected (count of issues, capped).
    For other commands: command-specific failure.
