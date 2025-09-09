permissionset 50901 "WMSPOC.Read"
{
    Assignable = true;
    Caption = 'WMS POC Read Permissions';

    Permissions =
        tabledata "IWX LP Header" = R,
        tabledata "IWX LP Line" = R;
}
