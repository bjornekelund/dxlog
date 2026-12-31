BEGIN {
  printf("# Digital Modes Club club station database\n");
  printf("# Last updated %s\n", strftime("%Y-%m-%d"));
  call = 0;
}
{
  if ($call ~ /^[0-9A-Z]/ && linex[$call] == "")
  {
      printf("%s=C\n", $call);
      lines[$call] = $0;
  }
  else if ($0 !~ /^(!|#|$)/)
  {
    printf("Ignored: \"%s\"\n", $0) > "/dev/stderr";
  }
}

