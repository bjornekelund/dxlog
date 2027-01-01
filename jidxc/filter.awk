BEGIN {
  printf("#00 Japan International DX Contest prefill database\n");
  FS = ",";
}
{
  if ($1 ~ /!!Order!!/)
  {
    call = FindColumn("Call");
    exch = FindColumn("State|Exch1");
  # printf\("%s --> call=%d exch=%d\n", $0, call, exch) > "/dev/stderr";
  }
  else if ($call ~ /^([78][J-N]|J[A-S])[0-9]{1,4}[A-Z]{1,5}(\/(J[ADR][0-9]|QRP|[M0-9]))?$/ && $exch ~/[0-9]{1,2}/)
  {
    if (lines[$call] != "")
    {
      # printf("\"%s\" reoccurs as \"%s\"\n", lines[$call], $0) > "/dev/stderr";
    }
    else
    {
      printf("%s=%s\n", $call, $exch);
      lines[$call] = $0;
    }
  }
  else if ($0 !~ /^(#|!| *$)/ && $2 != "")
  {
    printf("Ignored: \"%s\"\n", $0) > "/dev/stderr";
  }
}
