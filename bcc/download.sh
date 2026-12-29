#!/bin/bash
URL=https://www.bavarian-contest-club.de/data
WEBFILE=bcc-members.txt
DOWNLOAD=.downloaded
DBFILE=BCC_db.txt
XDTFILE=bcc-members.xdt
HELPERS=../_helpers/helpers.awk

# rm -f $WEBFILE
curl -sS $URL/$WEBFILE -o $DOWNLOAD

dos2unix -q $DOWNLOAD

if cmp -s $WEBFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: BCC"
    rm $DOWNLOAD
    exit 0
fi

if [ ! -s $DOWNLOAD ]; then
  echo "ERROR! Download of $WEBFILE failed. Aborting."
  exit 1
else
  mv $DOWNLOAD $WEBFILE
  gawk -f $HELPERS -f bcc.awk $WEBFILE | sort | sed 's/^#0. /# /g' > $DBFILE
  unix2dos -q $DBFILE
  echo Downloaded $DBFILE 
  ../_helpers/copytosourcetree.sh $DBFILE
  ../_helpers/uploaddb.sh $DBFILE
fi

rm -f $XDTFILE
curl -sS https://www.bavarian-contest-club.de/data/$XDTFILE -O

if [ ! -s $XDTFILE ]; then
  echo "ERROR! Download of member roster failed. Aborting."
  exit 1
else
  echo Downloaded $XDTFILE
  iconv -f ISO-8859-1 -t UTF-8 $XDTFILE -o $XDTFILE
  unix2dos -q $XDTFILE
  ../_xdt/upload.sh $XDTFILE
  echo Created $XDTFILE
fi


exit 0
