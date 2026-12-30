## Writes the proforma of Type3800 for TRNSYS 18 with TRNCode; `nimble dist` runs it with the folder to write in.
##
## The Type has its proforma beside it, in its group folder. It is written in the subfolder of its Studio category,
## with its icon from `assets`, where Studio looks.

import std/os

import ../vendor/trncode
import datetime/proforma3800

const Assets = currentSourcePath().parentDir.parentDir / "assets"

let dir = paramStr(1) / "Utility (Addons)" / "Datetime"
createDir dir
copyFileToDir(Assets / "Type3800.bmp", dir)
echo "wrote ", proforma3800.proforma.toXmltmf(dir / "Type3800.xmltmf")
