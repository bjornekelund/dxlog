BEGIN {
  printf("#00 Bulgarian DX Contest prefill database\n");
  FS = ",";
}
{
  if ($1 ~ /!!Order!!/)
  {
    call = FindColumn("Call");
    exch = FindColumn("Sect|Exch1");
  # printf\("%s --> call=%d col=%d\n", $0, call, col) > "/dev/stderr";
  }
  else if ( \
    $call ~ /^LZ[0-9]{1,4}[A-Z]{1,5}(\/([MP0-9]|QRP))?$/ && \
    $exch ~ /^(BU|BL|VN|VT|VD|VR|GA|DO|KA|KD|LV|MN|PA|PK|PL|PD|RZ|RS|SS|SL|SM|SF|SO|SZ|TA|HA|SN|YA)$/)
  {
    if (line[$call] != "")
    {
      # printf("\"%s\" reoccurs as \"%s\"\n", line[$call], $0) > "/dev/stderr";
    }
    else
    {
      line[$call] = $0;
      printf("%s=%s\n", $call, $exch);
    }
  }
  else if ($0 !~ /^(!|#|$)/)
  {
    printf("Ignored: \"%s\"\n", $0) > "/dev/stderr";
  }
}
