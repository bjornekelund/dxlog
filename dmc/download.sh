#!/bin/bash
MDBFILE=DMCM_db.txt
CDBFILE=DMCC_db.txt
MEMFILE=dmc-members.txt
CLUBFILE=dmc-stations.txt
DOWNLOAD=.downloaded
HELPERS=../_helpers/helpers.awk

curl -s https://digitalmodes.club/$MEMFILE -o $DOWNLOAD

if [ ! -f $DOWNLOAD ] || [ $(stat -c%s $DOWNLOAD 2>/dev/null) -lt 200 ]; then
  echo "ERROR! Download of $MEMFILE failed. Aborting."
  exit 1
else
  dos2unix -q $DOWNLOAD
  if cmp -s $MEMFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: DMC Members"
    rm $DOWNLOAD
  else
    mv $DOWNLOAD $MEMFILE
    gawk -f $HELPERS -f downloadm.awk $MEMFILE > $MDBFILE
    unix2dos -q $MDBFILE
    echo Downloaded $MDBFILE
    ../_helpers/copytosourcetree.sh $MDBFILE
    ../_helpers/uploaddb.sh $MDBFILE
  fi
fi

curl -s https://digitalmodes.club/$CLUBFILE -o $DOWNLOAD

if [ ! -f $DOWNLOAD ] || [ $(stat -c%s $DOWNLOAD 2>/dev/null) -lt 200 ]; then
  echo "ERROR! Download of $CLUBFILE failed. Aborting."
  exit 1
else
  dos2unix -q $DOWNLOAD
  if cmp -s $CLUBFILE $DOWNLOAD && [ -z "$1" ]; then
    echo "Nothing new: DMC Club Stations"
    rm $DOWNLOAD
  else
    mv $DOWNLOAD $CLUBFILE
    gawk -f $HELPERS -f downloadc.awk $CLUBFILE > $CDBFILE
    unix2dos -q $CDBFILE
    echo Downloaded $CDBFILE
    ../_helpers/copytosourcetree.sh $CDBFILE
    ../_helpers/uploaddb.sh $CDBFILE
  fi
fi

exit 0
