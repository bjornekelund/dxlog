#!/bin/bash
WEBFILE=Mitglieder.csv
OUTFILE=AGCW_db.txt
DOWNLOAD=.downloaded

rm -f $DOWNLOAD
curl -fsSL --connect-timeout 5 --max-time 20 https://www.agcw.de/wp-content/persist/$WEBFILE -o $DOWNLOAD || {\
    echo "ERROR! Download of member data file $WEBFILE failed. Aborting."
    rm -f $DOWNLOAD
    exit 1
}

dos2unix -q $DOWNLOAD

if cmp -s $WEBFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: AGCW"
    rm $DOWNLOAD
    exit 0
fi

mv $DOWNLOAD $WEBFILE

if [ ! -f $WEBFILE ] || [ $(stat -c%s $WEBFILE 2>/dev/null) -lt 100 ]; then
    echo "ERROR! Download of member data file $WEBFILE failed. Aborting."
    rm -f $WEBFILE
    exit 1
else
    echo Downloaded $WEBFILE, parsing...
    dos2unix -q $WEBFILE
    cat $WEBFILE | sed 's/Ø/0/g' | sed 's/ //g' | gawk -f download.awk | sort | sed 's/^#0. /# /g' > $OUTFILE
    echo Created $OUTFILE
    unix2dos -q $OUTFILE
    ../_helpers/copytosourcetree.sh $OUTFILE
    ../_helpers/uploaddb.sh $OUTFILE
fi

exit 0
