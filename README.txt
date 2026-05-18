WinPE Strelec boot menu scripts FINAL v8

v8 changes:
- Remove script no longer tries to delete the same GUID twice.
- Remove script deletes the WinPE entry by WIM path, then deletes {ramdiskoptions}.
- Add script sets {ramdiskoptions} description to PE_NAME, so Windows Boot Manager shows the correct name instead of "Ramdisk options".

Edit these lines in Add and Remove:
    set "PE_DRIVE=F:"
    set "PE_DIR=\SSTR"
    set "PE_WIM=strelec11x64Eng.wim"
    set "PE_NAME=Strelec WinPE 11"

Use:
- Add: right-click Add_WinPE_Strelec_to_BootMenu.cmd -> Run as administrator
- Remove: right-click Remove_WinPE_Strelec_from_BootMenu.cmd -> Run as administrator
- Fix: only for cleanup; after Fix, run Add again
