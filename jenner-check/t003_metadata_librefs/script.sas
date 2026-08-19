/* Adapted from get_metadata_librefs.sas (sashub/snippets).
   The original walks a live SAS Metadata Server with metadata_getnobj /
   metadata_getattr to enumerate SASLibrary objects and read each one's
   Libref attribute, which Jenner reports as "requires SAS Metadata Server
   (not available)" -- there is no server to query in this hosted context.
   To exercise the actual flat enumerate-and-filter loop (the do while
   counter, the conditional output on a successful attribute read) we
   swap the two metadata_* lookups for equivalent lookups against a small
   _temporary_ array of library URIs/librefs shaped like what the
   metadata server would return. The loop structure below is the
   author's original logic, unmodified. */

data work.libraries (keep=uri libref);
  length uri libref $256;

  /* mock stand-in for the metadata server's SASLibrary catalog */
  array _lib_uri{4}    $256 _temporary_ ('A5X1.LB0001','A5X1.LB0002','A5X1.LB0003','A5X1.LB0004');
  array _lib_libref{4} $256 _temporary_ ('SASDATA','SASHELP','WAREHOUS','ARCHIVE');

  n=1;
  do while (n<=dim(_lib_uri));
    uri = _lib_uri{n};
    libref = _lib_libref{n};
    if libref ne ' ' then output;
    n+1;
  end;
run;

proc sort data=work.libraries; by libref; run;

proc print data=work.libraries noobs; run;
