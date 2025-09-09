table 50902 "WMS Ship LP Buffer"
{
    DataClassification = ToBeClassified;
    TableType = Temporary;

    fields
    {
        field(1; "Shipment No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment No.';
        }
        field(2; "Shipment Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment Date';
        }
        field(3; "Sell-to Customer No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sell-to Customer No.';
        }
        field(4; "Sell-to Customer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sell-to Customer Name';
        }
        field(5; "Item No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Item No.';
        }
        field(6; "Item Description"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Item Description';
        }
        field(7; "Customer Item Reference"; Text[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'Customer Item Reference';
        }
        field(8; "License Plate No."; Code[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'License Plate No.';
        }
        field(9; "Pallet Counter Text"; Text[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Pallet Counter Text';
        }
        field(10; "Picked PCS"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Picked PCS';
            DecimalPlaces = 0 : 5;
        }
        field(11; "Case Qty"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Case Qty';
            DecimalPlaces = 0 : 5;
        }
        field(12; "Number of Cases"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Number of Cases';
            DecimalPlaces = 0 : 2;
        }
        field(13; "Pallet Case Qty"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Pallet Case Qty';
            DecimalPlaces = 0 : 2;
        }
        field(14; "Shipment Length"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment Length';
            DecimalPlaces = 0 : 2;
        }
        field(15; "Shipment Width"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment Width';
            DecimalPlaces = 0 : 2;
        }
        field(16; "Shipment Height"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment Height';
            DecimalPlaces = 0 : 2;
        }
        field(17; "Shipment Weight"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Shipment Weight';
            DecimalPlaces = 0 : 3;
        }
        field(18; "Weight Unit of Measure"; Code[10])
        {
            DataClassification = ToBeClassified;
            Caption = 'Weight Unit of Measure';
        }
    }

    keys
    {
        key(PK; "Shipment No.", "License Plate No.", "Item No.")
        {
            Clustered = true;
        }
    }
}
