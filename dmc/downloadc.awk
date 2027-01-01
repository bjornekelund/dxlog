BEGIN {
  printf("# Digital Modes Club stations database\n");
  printf("# Last updated %s\n", strftime("%Y-%m-%d"));
  call = 0;
}
{
  if (IsValidCall($call))
  {
      printf("%s=C\n", $call);
  }
  else if ($0 !~ /^(#|$)/)
  {
    printf("Ignored: \"%s\"\n", $0) > "/dev/stderr";
  }
}

