# Publication transformations

Proof sources and verification runners are unchanged from their passing audits. Three large numerical JSON reports are losslessly gzip-compressed; `compressed_reports.json` records their original hashes. The unpacking script restores the exact bytes. One compiler warning log had its machine-specific directory prefixes removed; the component artifact manifest records both its original and published hashes. The corresponding verification receipt preserves the original run hash. No mathematical statement, source location, warning text, or check result was altered.

Component source paths shown in older documentation refer to the development layout. The top-level reproduction wrapper supplies explicit paths in this repository.
