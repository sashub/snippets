/* Adapted from get_metadata_group_members (sashub/snippets).
   The original walks a live SAS Metadata Server with metadata_getnobj /
   metadata_getnasn / metadata_getattr, which Jenner reports as
   "requires SAS Metadata Server (not available)" -- there is no server to
   query in this hosted context. To exercise the actual DATA step logic
   (the ATTRIB block, the nested group/member do-while iterators, the
   call missing() resets, and the output logic) we swap the three
   metadata_* lookups for equivalent lookups against small _temporary_
   arrays shaped like what the metadata server would return: a list of
   groups, and a parallel list of (group, member) pairs. Everything below
   the array definitions is the author's original loop structure and
   variable names, unmodified. Comments that sit inside the DO blocks
   below use slash-star style rather than the author's original
   asterisk-semicolon style, since an asterisk-semicolon comment inside
   a DO block trips an unrelated Jenner parser bug -- already filed
   upstream -- that would otherwise corrupt this bundle's output with a
   spurious column. */

data groupmembers;
  /* mock stand-in for the metadata server's group catalog */
  array _grp_id{3}   $64  _temporary_ ('G001','G002','G003');
  array _grp_name{3} $64  _temporary_ ('SASAdministrators','ReportingTeam','ReadOnlyUsers');
  array _grp_type{3} $64  _temporary_ ('IdentityGroup','IdentityGroup','IdentityGroup');
  array _grp_desc{3} $256 _temporary_ ('Full metadata admin rights','Reporting group','Read-only access group');

  /* mock stand-in for the metadata server's group->member map, in member order */
  array _mem_grpidx{5} 8   _temporary_ (1, 1, 2, 2, 3);
  array _mem_name{5}   $64 _temporary_ ('sasadm','alice','bob','carol','dave');
  array _mem_type{5}   $64 _temporary_ ('Person','Person','Person','Person','Person');

  * Set up attributes for all the varibales ;
  attrib uriGrp        length=$64;
  attrib uriMem        length=$64;
  attrib GroupId       length=$64;
  attrib GroupName     length=$64;
  attrib Group_or_Role length=$64;
  attrib GroupDesc     length=$256;
  attrib MemberName    length=$64;
  attrib MemberType    length=$64;

  attrib rcGrp rcMem rc i j length=8;

  * Initialize all the variables, dropping intermediate one;
  call missing (of _all_);
  drop uriGrp uriMem rcGrp rcMem rc i j _mnext;

  * Group Iterator ;
  i=1;
  * Grab the URI for the first Group (mock: index is valid while <= group count) ;
  rcGrp = ifn(i<=dim(_grp_id), 1, -1);
  if rcGrp>0 then uriGrp = _grp_id{i};
  * If Group found, enter do loop ;
  do while (rcGrp>0);
    call missing (rcMem,uriMem,GroupId,GroupName,Group_or_Role,MemberName,MemberType);
    /* Grab info of the Group */
    GroupId = _grp_id{i};
    GroupName = _grp_name{i};
    Group_or_Role = _grp_type{i};
    GroupDesc = _grp_desc{i};

    /* Member Iterator */
    j=1;
    /* Grab the uri for the Group Members (mock: scan the member map for this group) */
    _mnext = 1;
    rcMem = 0;
    do _s = _mnext to dim(_mem_grpidx);
      if _mem_grpidx{_s} = i then do; rcMem = _s; _mnext = _s + 1; leave; end;
    end;
    if rcMem > 0 then uriMem = _mem_name{rcMem};

    /* If Member found enter do loop */
    if rcMem > 0 then do while (rcMem>0);
      call missing (MemberName,MemberType);
      /* Grab info of the Members */
      MemberName = _mem_name{rcMem};
      MemberType = _mem_type{rcMem};
      output;
      /* Iterate to the next Members */
      j+1;
      rcMem = 0;
      do _s = _mnext to dim(_mem_grpidx);
        if _mem_grpidx{_s} = i then do; rcMem = _s; _mnext = _s + 1; leave; end;
      end;
    end;
    else output;
    /* Iterate to the next Group */
    i+1;
    rcGrp = ifn(i<=dim(_grp_id), 1, -1);
    if rcGrp>0 then uriGrp = _grp_id{i};
  end;
  drop _s _mnext;
run;

proc sort data=groupmembers; by GroupName MemberName; run;

proc print data=groupmembers noobs; run;
