/* Adapted from get_metadata_folders.sas (sashub/snippets).
   The original walks a live SAS Metadata Server with metadata_getnobj /
   metadata_getnasn / metadata_getattr to enumerate folders and climb each
   folder's ParentTree chain, which Jenner reports as "requires SAS
   Metadata Server (not available)" -- there is no server to query in this
   hosted context. To exercise the actual path-building logic (the
   strip(parent_name)||'/'||strip(tree_path) concatenation walking up a
   parent chain) we swap the metadata_* lookups for equivalent lookups
   against a small _temporary_ array shaped like a metadata folder tree:
   each folder has a name and a parent index (0 = root, no parent). The
   string-building loop below is the author's original logic, unmodified. */

data paths (keep=tree_path uri treetype);
  length tree_path $500 uri tree_uri parent_uri parent_name TreeType PublicType $256;

  /* mock stand-in for the metadata server's folder tree:
     index, name, parent index (0 = no parent) */
  array _f_name{6}   $256 _temporary_ ('Products','Reports','Q1','Q2','Shared Data','Archive');
  array _f_parent{6} 8    _temporary_ (0, 0, 2, 2, 1, 1);

  n=1;
  do while(n<=dim(_f_name));
    /* code for getting the metadata path */
    uri = cats('F', put(n,z3.));
    tree_path = _f_name{n};
    TreeType = 'Folder';
    PublicType = 'Folder';
    tree_uri_idx = n;
    do while (_f_parent{tree_uri_idx} > 0);
      parent_uri_idx = _f_parent{tree_uri_idx};
      parent_name = _f_name{parent_uri_idx};
      tree_path=strip(parent_name)||'/'||strip(tree_path);
      tree_uri_idx = parent_uri_idx;
    end;
    tree_path='/'||strip(tree_path);
    output;
    n+1;
  end;
  drop tree_uri_idx parent_uri_idx;
run;

proc sort data=paths; by tree_path; run;

proc print data=paths noobs; run;
