permissionset 50903 "WMS Ship"
{
    Assignable = true;
    Caption = 'WMS Ship Permissions';

    Permissions =
        tabledata "Warehouse Shipment Header" = R,
        tabledata "Warehouse Shipment Line" = R,
        tabledata "DSHIP Package Line Buffer" = R,
        tabledata "IWX LP Header" = R,
        tabledata "IWX LP Line" = R,
        tabledata "Item Unit of Measure" = R,
        tabledata "Item Reference" = R,
        tabledata "WMS Ship LP Buffer" = RIMD;
}
