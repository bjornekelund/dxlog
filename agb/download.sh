#!/bin/bash
WEBFILE=agb-list.txt
OUTFILE=AGB_db.txt
DOWNLOAD=.downloaded
#set -x 

rm -f $DOWNLOAD
curl -fsSL --connect-timeout 5 --max-time 20 http://ev5agb.com/club/$WEBFILE -o $DOWNLOAD || {\
    echo "ERROR! Download of member data file $WEBFILE failed. Aborting."
    rm -f $DOWNLOAD
    exit 1
}

dos2unix -q $DOWNLOAD

if cmp -s $WEBFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: AGB"
    rm $DOWNLOAD
    exit 0
fi

mv $DOWNLOAD $WEBFILE

if [ ! -f $WEBFILE ] || [ $(stat -c%s $WEBFILE 2>/dev/null) -lt 1000 ]; then
    echo "ERROR! Download of member data file $WEBFILE failed. Aborting."
    rm -f $WEBFILE
    exit 1
else
    echo Downloaded $WEBFILE, parsing...
    dos2unix -q $WEBFILE
    gawk -f download.awk $WEBFILE | sort | sed 's/^#0. /# /g' > $OUTFILE
    echo Created $OUTFILE
    unix2dos -q $OUTFILE
    ../_helpers/copytosourcetree.sh $OUTFILE
    ../_helpers/uploaddb.sh $OUTFILE
fi

exit 0
