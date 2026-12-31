BEGIN {
  printf("#00 ARRL Field Day prefill database\n");
  FS = ",";
}
{
  if ($1 ~ /!!Order!!/)
  {
    call = FindColumn("Call");
    exch = FindColumn("Exch1");
    sect = FindColumn("Sect");
    # printf("%s --> call=%d exch=%d sect=%d\n", $0, call, exch, sect) > "/dev/stderr";
  }
  else if (line[$call] != "")
  {
    # printf("\"%s\" reoccurs as \"%s\"\n", line[$call], $0) > "/dev/stderr";
  }
  else if ($exch !~ /^|[1-9][0-9]?[A-F]$/)
  {
    printf("Problem category: \"%s\"\n", $0) > "/dev/stderr";
  }
  else if (IsUScall($call))
  {
    if ($sect ~ /^(AK|AL|AR|AZ|CO|CT|DE|EB|EMA|ENY|EPA|EWA|GA|IA|ID|IL|IN|KS|KY|LA|LAX|MDC|ME|MI|MN|MO|MS|MT|NC|ND|NE|NFL|NH|NLI|NM|NNJ|NNY|NTX|NV|OH|OK|OR|ORG|PAC|PR|RI|SB|SC|SCV|SD|SDG|SF|SFL|SJV|SNJ|STX|SV|TN|UT|VA|VI|VT|WCF|WI|WMA|WNY|WPA|WTX|WV|WWA|WY)$/ \
     || $sect ~ /^$/ && $exch !~ /^$/)
    {
      printf("%s=%s;%s\n", $call, $exch, $sect);
      line[$call] = $0;
    }
    else if ($sect != "")
    {
      printf("Problem ARRL section: \"%s\"\n", $0) > "/dev/stderr";
    }
  }
  else if (IsVEcall($call))
  {
    if ($sect == "GTA") $sect = "GH";
    if ($sect == "NT") $sect = "TER";
    if ($sect == "MAR") $sect = "";
    if ($sect ~ /^(AB|BC|GH|MB|NB|NL|NS|ONE|ONN|ONS|PE|QC|SK|TER)$/ || $sect ~ /^$/ && $exch !~ /^$/)
    {
      printf("%s=%s;%s\n", $call, $exch, $sect);
      line[$call] = $0;
    }
    else if ($sect != "")
    {
      printf("Problem RAC section: \"%s\"\n", $0) > "/dev/stderr";
    }
  }
  else if ($0 !~ /^(!|#|$)/)
  {
    if ($sect ~ /^DX$/)
    {
      printf("%s=%s;%s\n", $call, $exch, $sect);
      line[$call] = $0;
    }
    else if ($sect != "")
    {
      printf("Problem DX station  : \"%s\"\n", $0) > "/dev/stderr";
    }
  }
}

