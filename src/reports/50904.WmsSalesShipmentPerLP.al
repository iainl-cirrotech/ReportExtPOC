report 50904 "WMS Sales Shipment per LP"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'WMS Sales Shipment per License Plate';
    DefaultLayout = Word;
    WordLayout = 'Reports/WmsSalesShipmentPerLP.docx';

    dataset
    {
        dataitem(Buf; "WMS Ship LP Buffer")
        {
            UseTemporary = true;

            column(ShipmentNo; "Shipment No.")
            {
                IncludeCaption = true;
            }
            column(ShipmentDate; "Shipment Date")
            {
                IncludeCaption = true;
            }
            column(SelltoCustomerNo; "Sell-to Customer No.")
            {
                IncludeCaption = true;
            }
            column(SelltoCustomerName; "Sell-to Customer Name")
            {
                IncludeCaption = true;
            }
            column(ItemNo; "Item No.")
            {
                IncludeCaption = true;
            }
            column(ItemDescription; "Item Description")
            {
                IncludeCaption = true;
            }
            column(CustomerItemReference; "Customer Item Reference")
            {
                IncludeCaption = true;
            }
            column(LicensePlateNo; "License Plate No.")
            {
                IncludeCaption = true;
            }
            column(PalletCounterText; "Pallet Counter Text")
            {
                IncludeCaption = true;
            }
            column(PickedPCS; "Picked PCS")
            {
                IncludeCaption = true;
            }
            column(CaseQty; "Case Qty")
            {
                IncludeCaption = true;
            }
            column(NumberofCases; "Number of Cases")
            {
                IncludeCaption = true;
            }
            column(PalletCaseQty; "Pallet Case Qty")
            {
                IncludeCaption = true;
            }
            column(ShipmentLength; "Shipment Length")
            {
                IncludeCaption = true;
            }
            column(ShipmentWidth; "Shipment Width")
            {
                IncludeCaption = true;
            }
            column(ShipmentHeight; "Shipment Height")
            {
                IncludeCaption = true;
            }
            column(ShipmentWeight; "Shipment Weight")
            {
                IncludeCaption = true;
            }
            column(WeightUnitofMeasure; "Weight Unit of Measure")
            {
                IncludeCaption = true;
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(ShipmentNoFilter; ShipmentNoFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Shipment No. Filter';
                        ToolTip = 'Specify a filter for the Warehouse Shipment No.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            WarehouseShipmentHeader: Record "Warehouse Shipment Header";
                        begin
                            if Page.RunModal(Page::"Warehouse Shipment List", WarehouseShipmentHeader) = Action::LookupOK then begin
                                Text := WarehouseShipmentHeader."No.";
                                exit(true);
                            end;
                        end;
                    }
                }
            }
        }
    }

    var
        ShipmentNoFilter: Text[250];

    trigger OnPreReport()
    begin
        BuildBuffer();
    end;

    local procedure BuildBuffer()
    var
        WarehouseShipmentHeader: Record "Warehouse Shipment Header";
        WarehouseShipmentLine: Record "Warehouse Shipment Line";
        IWXLPHeader: Record "IWX LP Header";
        IWXLPLine: Record "IWX LP Line";
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        ItemReference: Record "Item Reference";
        SalesHeader: Record "Sales Header";
        Customer: Record Customer;
        LPCounters: Dictionary of [Code[50], Integer];
        LPTotals: Dictionary of [Text[50], Integer];
        LPNo: Code[50];
        Counter: Integer;
        TotalLPs: Integer;
        CaseQtyValue: Decimal;
        PalletQtyValue: Decimal;
        PickedQtyPCS: Decimal;
        LPIndex: Integer;
    begin
        Buf.Reset();
        Buf.DeleteAll();

        // Debug: Check what filter is being applied
        // Message('ShipmentNoFilter: %1', ShipmentNoFilter);

        // Apply filter if specified
        if ShipmentNoFilter <> '' then
            WarehouseShipmentHeader.SetFilter("No.", ShipmentNoFilter);

        // Debug: Check if warehouse shipment is found
        if not WarehouseShipmentHeader.FindSet() then begin
            // Message('No warehouse shipment found with filter: %1', ShipmentNoFilter);
            exit;
        end;

        // Message('Found %1 warehouse shipment(s)', WarehouseShipmentHeader.Count);

        if WarehouseShipmentHeader.FindSet() then
            repeat
                // Message('Processing shipment: %1', WarehouseShipmentHeader."No.");

                // Find LP Headers directly linked to this warehouse shipment
                IWXLPHeader.SetRange("Source Document", IWXLPHeader."Source Document"::Shipment);
                IWXLPHeader.SetRange("Source No.", WarehouseShipmentHeader."No.");

                // Debug: Check if LP headers are found
                if not IWXLPHeader.FindSet() then begin
                    // Message('No LP Headers found for shipment: %1', WarehouseShipmentHeader."No.");
                    continue;
                end;

                // Message('Found %1 LP Header(s) for shipment: %2', IWXLPHeader.Count, WarehouseShipmentHeader."No.");

                if IWXLPHeader.FindSet() then
                    repeat
                        // Message('Processing LP: %1', IWXLPHeader."No.");

                        // Find LP Lines for each license plate to get item details
                        IWXLPLine.SetRange("License Plate No.", IWXLPHeader."No.");
                        IWXLPLine.SetRange(Type, IWXLPLine.Type::Item);

                        // Debug: Check if LP lines are found
                        if not IWXLPLine.FindSet() then begin
                            // Message('No LP Lines found for LP: %1', IWXLPHeader."No.");
                            continue;
                        end;

                        // Message('Found %1 LP Line(s) for LP: %2', IWXLPLine.Count, IWXLPHeader."No.");

                        if IWXLPLine.FindSet() then
                            repeat
                                // Message('Processing LP Line - Item: %1, Qty: %2', IWXLPLine."No.", IWXLPLine."Quantity (Base)");

                                // Get corresponding warehouse shipment line for this item
                                WarehouseShipmentLine.SetRange("No.", WarehouseShipmentHeader."No.");
                                WarehouseShipmentLine.SetRange("Item No.", IWXLPLine."No.");

                                // Debug: Check if warehouse shipment line is found
                                if not WarehouseShipmentLine.FindFirst() then begin
                                    // Message('No Warehouse Shipment Line found for Item: %1 in Shipment: %2', IWXLPLine."No.", WarehouseShipmentHeader."No.");
                                    continue;
                                end;

                                // Message('Found Warehouse Shipment Line for Item: %1', IWXLPLine."No.");

                                if WarehouseShipmentLine.FindFirst() then begin
                                    // Initialize buffer record
                                    Buf.Init();
                                    Buf."Shipment No." := WarehouseShipmentHeader."No.";
                                    Buf."Shipment Date" := IWXLPHeader."Shipment Date";

                                    // Get customer information from source sales order
                                    Clear(SalesHeader);
                                    Clear(Customer);

                                    // Try to find the source sales order from warehouse shipment line
                                    if WarehouseShipmentLine."Source Type" = Database::"Sales Line" then begin
                                        if SalesHeader.Get(SalesHeader."Document Type"::Order, WarehouseShipmentLine."Source No.") then begin
                                            Buf."Sell-to Customer No." := SalesHeader."Sell-to Customer No.";
                                            Buf."Sell-to Customer Name" := SalesHeader."Sell-to Customer Name";
                                        end else begin
                                            // If sales header lookup fails, try getting customer directly
                                            if Customer.Get(WarehouseShipmentLine."Source No.") then begin
                                                Buf."Sell-to Customer No." := Customer."No.";
                                                Buf."Sell-to Customer Name" := Customer.Name;
                                            end;
                                        end;
                                    end else begin
                                        // Fallback: Try to find any sales order related to this warehouse shipment
                                        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
                                        SalesHeader.SetFilter("No.", WarehouseShipmentLine."Source No.");
                                        if SalesHeader.FindFirst() then begin
                                            Buf."Sell-to Customer No." := SalesHeader."Sell-to Customer No.";
                                            Buf."Sell-to Customer Name" := SalesHeader."Sell-to Customer Name";
                                        end;
                                    end;

                                    // Final fallback: If we still don't have customer info, leave blank with a comment
                                    if (Buf."Sell-to Customer No." = '') and (Buf."Sell-to Customer Name" = '') then begin
                                        Buf."Sell-to Customer No." := 'N/A';
                                        Buf."Sell-to Customer Name" := 'Customer info not available';
                                    end;

                                    Buf."Item No." := WarehouseShipmentLine."Item No.";
                                    Buf."Item Description" := WarehouseShipmentLine.Description;
                                    Buf."License Plate No." := IWXLPHeader."No.";

                                    // Get dimensional data from LP Header - prefer shipment dimensions
                                    if IWXLPHeader."Shipment Length" <> 0 then
                                        Buf."Shipment Length" := IWXLPHeader."Shipment Length"
                                    else
                                        Buf."Shipment Length" := IWXLPHeader.Length;

                                    if IWXLPHeader."Shipment Width" <> 0 then
                                        Buf."Shipment Width" := IWXLPHeader."Shipment Width"
                                    else
                                        Buf."Shipment Width" := IWXLPHeader.Width;

                                    if IWXLPHeader."Shipment Height" <> 0 then
                                        Buf."Shipment Height" := IWXLPHeader."Shipment Height"
                                    else
                                        Buf."Shipment Height" := IWXLPHeader.Height;

                                    // Get weight data from LP Header - prefer shipment weight
                                    if IWXLPHeader."Shipment Gross Weight" <> 0 then
                                        Buf."Shipment Weight" := IWXLPHeader."Shipment Gross Weight"
                                    else
                                        Buf."Shipment Weight" := IWXLPHeader."Current Gross Weight";

                                    Buf."Weight Unit of Measure" := IWXLPHeader."Weight Unit of Measure";

                                    // Calculate picked quantity in PCS from IWX LP Line (current item)
                                    PickedQtyPCS := IWXLPLine."Quantity (Base)";
                                    Buf."Picked PCS" := PickedQtyPCS;

                                    // Get Case Qty from Item Unit of Measure
                                    CaseQtyValue := 0;
                                    if ItemUnitOfMeasure.Get(WarehouseShipmentLine."Item No.", 'CASE') then
                                        CaseQtyValue := ItemUnitOfMeasure."Qty. per Unit of Measure";
                                    Buf."Case Qty" := CaseQtyValue;

                                    // Calculate Number of Cases (with division guard)
                                    if CaseQtyValue > 0 then
                                        Buf."Number of Cases" := Round(PickedQtyPCS / CaseQtyValue, 0.01)
                                    else
                                        Buf."Number of Cases" := 0;

                                    // Get Pallet Qty and calculate Pallet Case Qty
                                    PalletQtyValue := 0;
                                    if ItemUnitOfMeasure.Get(WarehouseShipmentLine."Item No.", 'PALLET') then
                                        PalletQtyValue := ItemUnitOfMeasure."Qty. per Unit of Measure";

                                    if CaseQtyValue > 0 then
                                        Buf."Pallet Case Qty" := Round(PalletQtyValue / CaseQtyValue, 0.01)
                                    else
                                        Buf."Pallet Case Qty" := 0;

                                    // Get Customer Item Reference
                                    Buf."Customer Item Reference" := '';
                                    ItemReference.SetRange("Item No.", WarehouseShipmentLine."Item No.");
                                    ItemReference.SetRange("Reference Type", ItemReference."Reference Type"::Customer);
                                    ItemReference.SetRange("Unit of Measure", 'PCS');
                                    if ItemReference.FindFirst() then
                                        Buf."Customer Item Reference" := ItemReference."Reference No."
                                    else begin
                                        // Try without PCS filter as fallback
                                        ItemReference.SetRange("Unit of Measure");
                                        if ItemReference.FindFirst() then
                                            Buf."Customer Item Reference" := ItemReference."Reference No.";
                                    end;

                                    // Store LP for counter calculation
                                    if not LPCounters.ContainsKey(Buf."License Plate No.") then begin
                                        LPCounters.Add(Buf."License Plate No.", 0);
                                        if LPTotals.ContainsKey(Buf."Shipment No.") then
                                            LPTotals.Set(Buf."Shipment No.", LPTotals.Get(Buf."Shipment No.") + 1)
                                        else
                                            LPTotals.Add(Buf."Shipment No.", 1);
                                    end;

                                    // Debug: Show what's being inserted
                                    // Message('Inserting: Shipment=%1, LP=%2, Item=%3, Customer=%4',
                                    //         Buf."Shipment No.", Buf."License Plate No.", Buf."Item No.", Buf."Sell-to Customer Name");

                                    Buf.Insert();
                                    // Message('Buffer record inserted for LP: %1, Item: %2', Buf."License Plate No.", Buf."Item No.");
                                end;
                            until IWXLPLine.Next() = 0;
                    until IWXLPHeader.Next() = 0;
            until WarehouseShipmentHeader.Next() = 0;

        // Second pass: Set pallet counter text
        Buf.Reset();
        if Buf.FindSet(true) then begin
            // Build unique LP list per shipment for proper indexing
            Clear(LPCounters);
            repeat
                if not LPCounters.ContainsKey(Buf."License Plate No.") then begin
                    LPIndex := LPCounters.Count + 1;
                    LPCounters.Add(Buf."License Plate No.", LPIndex);
                end;
            until Buf.Next() = 0;

            // Apply counter text
            Buf.Reset();
            if Buf.FindSet(true) then
                repeat
                    LPIndex := LPCounters.Get(Buf."License Plate No.");
                    TotalLPs := 0;
                    if LPTotals.ContainsKey(Buf."Shipment No.") then
                        TotalLPs := LPTotals.Get(Buf."Shipment No.");

                    Buf."Pallet Counter Text" := StrSubstNo('%1 of %2', LPIndex, TotalLPs);
                    Buf.Modify();
                until Buf.Next() = 0;
        end;
    end;
}
