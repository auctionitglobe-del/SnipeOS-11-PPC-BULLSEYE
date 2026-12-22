SnipeOS 13D — offline diagnostics (/diag)
========================================

Air-gapped friendly. No downloads, no remote installers, no website links.
Ships on the live ISO and on installed systems.

Where
  /diag                 ← this folder (always on the disk)
  ~/diag                ← shortcut from your home (same tools)
  Desktop → “SnipeOS Diagnostics” opens this folder

Reports land on your Desktop as:
  SnipeOS-diag-<what>-YYYY-MM-DD_HHMMSS.txt

Run (open a terminal):

  sudo /diag/run-full.sh       # hardware + drivers + logs + disk + RAM
  sudo /diag/run-drivers.sh    # drivers / GPU / modules only
  sudo /diag/run-disk.sh       # SMART health (add --long for extended test)
  sudo /diag/run-ram.sh        # bounded online memtester

Notes
  • Works on live USB and installed systems.
  • Does NOT apt-upgrade or install packages (safe on live overlay).
  • ClamAV / memtester / smartctl only run if already on the image.
  • Attach the Desktop .txt when asking for help.

Optional env
  SNIPEOS_DIAG_YES=1           skip Type YES prompt
  SNIPEOS_DIAG_MEMTEST_MIB=512 force RAM test size
  SNIPEOS_DIAG_SMART_LONG=1    same as run-disk.sh --long
