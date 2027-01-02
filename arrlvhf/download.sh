#!/bin/bash
BASEFILE="BASEFILE.txt"
FILEJAN="ARRL-VHF-JAN.txt"
FILEJUN="ARRL-VHF-JUN.txt"
FILESEP="ARRL-VHF-SEP.txt"
AWKFILE="download.awk"
TMPFILE1=".downloaded"
TMPFILE2=".tmpoutfile"
HELPERS="../_helpers/helpers.awk"
DBFILE=ARRL-VHF_db.txt

./getfile.sh $FILEJAN $1
jan=$?
./getfile.sh $FILEJUN $1
jun=$?
./getfile.sh $FILESEP $1
sep=$?

# echo status $jan $jun $sep

if [[ $jan -eq 2 || $jun -eq 2 || $sep -eq 2 ]]; then
  if [ -s $BASEFILE ]; then
    dos2unix -q $BASEFILE
    echo "Appended base file."
    cat $FILEJAN $FILEJUN $FILESEP $BASEFILE | gawk -f $HELPERS -f $AWKFILE > $TMPFILE2
  else
    cat $FILEJAN $FILEJUN $FILESEP | gawk -f $HELPERS -f $AWKFILE > $TMPFILE2
  fi


  sort $TMPFILE2 | sed 's/^#0. /# /g' > $DBFILE

  unix2dos -q $DBFILE
  echo Created $DBFILE

  rm -f $TMPFILE1 $TMPFILE2

  ../_helpers/copytosourcetree.sh $DBFILE
  ../_helpers/uploaddb.sh $DBFILE
fi

exit 0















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
  gawk -f $HELPERS -f download.awk $WEBFILE | sort | sed 's/^#0. /# /g' > $DBFILE
  unix2dos -q $DBFILE
  echo Downloaded $DBFILE
  ../_helpers/copytosourcetree.sh $DBFILE
  ../_helpers/uploaddb.sh $DBFILE
fi

rm -f $XDTFILE
curl -sS https://www.bavarian-contest-club.de/data/$XDTFILE -O

if [ ! -s $XDTFILE ]; then
  echo "ERROR! Download of $XDTFILE failed. Aborting."
  exit 1
else
  iconv -f ISO-8859-1 -t UTF-8 $XDTFILE -o $XDTFILE
  unix2dos -q $XDTFILE
  echo Downloaded $XDTFILE
  ../_xdt/upload.sh $XDTFILE
fi

exit 0
