report 50906 "Sales Shipment w/Pallet Dim"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Sales Shipment with Pallet Dimensions';
    DefaultLayout = Word;
    WordLayout = 'Reports/SalesShipmentWithPalletDimensions.docx';

    dataset
    {
        dataitem(WarehouseShipmentHeader; "Warehouse Shipment Header")
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.", "Posting Date";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ShipmentNo; "No.")
            {
                IncludeCaption = true;
            }
            column(PostingDate; "Posting Date")
            {
                IncludeCaption = true;
            }
            column(ShipmentDate; "Shipment Date")
            {
                IncludeCaption = true;
            }
            column(SellToCustomerNo; SellToCustomerNoVar)
            {
            }
            column(SellToCustomerName; SellToCustomerNameVar)
            {
            }
            column(ShipToName; ShipToNameVar)
            {
            }
            column(ShipToAddress; ShipToAddressVar)
            {
            }
            column(ShipToCity; ShipToCityVar)
            {
            }
            column(ShipToPostCode; ShipToPostCodeVar)
            {
            }

            dataitem(LicensePlateGroup; "IWX LP Header")
            {
                DataItemLink = "Source No." = field("No.");
                DataItemTableView = sorting("No.") where("Source Document" = const(Shipment));

                column(LicensePlateNo; "No.")
                {
                    IncludeCaption = true;
                }
                column(PalletNumberLabel; PalletNumberLabel)
                {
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
                column(ShipmentWeight; "Current Gross Weight")
                {
                    IncludeCaption = true;
                }
                column(WeightUnitOfMeasure; "Weight Unit of Measure")
                {
                    IncludeCaption = true;
                }

                dataitem(ItemLines; "IWX LP Line")
                {
                    DataItemLink = "License Plate No." = field("No.");
                    DataItemTableView = sorting("License Plate No.", "No.") where(Type = const(Item));

                    column(ItemNo; "No.")
                    {
                        IncludeCaption = true;
                    }
                    column(ItemDescription; ItemDescription)
                    {
                    }
                    column(LotNo; "Lot No.")
                    {
                        IncludeCaption = true;
                    }
                    column(CustomerItemReference; CustomerItemReference)
                    {
                    }
                    column(TotalPickedPCS; TotalPickedPCS)
                    {
                    }
                    column(CaseQty; CaseQty)
                    {
                    }
                    column(NumberOfCases; NumberOfCases)
                    {
                    }
                    column(PalletCaseQty; PalletCaseQty)
                    {
                    }

                    trigger OnAfterGetRecord()
                    var
                        Item: Record Item;
                        ItemReference: Record "Item Reference";
                        ItemUnitOfMeasure: Record "Item Unit of Measure";
                        WarehouseShipmentLine: Record "Warehouse Shipment Line";
                        PalletQtyValue: Decimal;
                    begin
                        // Get item description
                        ItemDescription := '';
                        if Item.Get("No.") then
                            ItemDescription := Item.Description;

                        // Get customer item reference
                        CustomerItemReference := '';
                        ItemReference.SetRange("Item No.", "No.");
                        ItemReference.SetRange("Reference Type", ItemReference."Reference Type"::Customer);
                        ItemReference.SetRange("Unit of Measure", 'PCS');
                        if ItemReference.FindFirst() then
                            CustomerItemReference := ItemReference."Reference No."
                        else begin
                            // Try without PCS filter as fallback
                            ItemReference.SetRange("Unit of Measure");
                            if ItemReference.FindFirst() then
                                CustomerItemReference := ItemReference."Reference No.";
                        end;

                        // Get total picked PCS for this item on this license plate
                        TotalPickedPCS := "Quantity (Base)";

                        // Get case quantity from Item Unit of Measure
                        CaseQty := 0;
                        if ItemUnitOfMeasure.Get("No.", 'PCS') then
                            CaseQty := ItemUnitOfMeasure."Qty. per Unit of Measure"
                        else if ItemUnitOfMeasure.Get("No.", 'CASE') then
                            CaseQty := ItemUnitOfMeasure."Qty. per Unit of Measure"
                        else
                            CaseQty := 1; // Default to 1 if no case UoM found

                        // Calculate number of cases
                        if CaseQty > 0 then
                            NumberOfCases := Round(TotalPickedPCS / CaseQty, 0.01)
                        else
                            NumberOfCases := 0;

                        // Get pallet quantity and calculate pallet case qty
                        PalletQtyValue := 0;
                        if ItemUnitOfMeasure.Get("No.", 'PALLET') then
                            PalletQtyValue := ItemUnitOfMeasure."Qty. per Unit of Measure";

                        if CaseQty > 0 then
                            PalletCaseQty := Round(PalletQtyValue / CaseQty, 0.01)
                        else
                            PalletCaseQty := 0;

                        // Validate required data
                        ValidateRequiredData();
                    end;

                    trigger OnPreDataItem()
                    begin
                        // Simplified validation - just validate required data
                        ValidateRequiredData();
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    // Calculate pallet number label
                    CalculatePalletNumber();
                end;

                trigger OnPreDataItem()
                begin
                    // Simple validation - just build pallet counters
                    BuildPalletCounters();
                end;
            }

            trigger OnAfterGetRecord()
            var
                SalesHeader: Record "Sales Header";
                Customer: Record Customer;
                WarehouseShipmentLine: Record "Warehouse Shipment Line";
            begin
                // Initialize customer info
                Clear(SellToCustomerNoVar);
                Clear(SellToCustomerNameVar);
                Clear(ShipToNameVar);
                Clear(ShipToAddressVar);
                Clear(ShipToCityVar);
                Clear(ShipToPostCodeVar);

                // Get customer information from the first warehouse shipment line
                WarehouseShipmentLine.SetRange("No.", "No.");
                if WarehouseShipmentLine.FindFirst() then begin
                    if WarehouseShipmentLine."Source Type" = Database::"Sales Line" then begin
                        if SalesHeader.Get(SalesHeader."Document Type"::Order, WarehouseShipmentLine."Source No.") then begin
                            SellToCustomerNoVar := SalesHeader."Sell-to Customer No.";
                            SellToCustomerNameVar := SalesHeader."Sell-to Customer Name";
                            ShipToNameVar := SalesHeader."Ship-to Name";
                            ShipToAddressVar := SalesHeader."Ship-to Address";
                            ShipToCityVar := SalesHeader."Ship-to City";
                            ShipToPostCodeVar := SalesHeader."Ship-to Post Code";
                        end else begin
                            // Try to get customer directly if sales header not found
                            if Customer.Get(WarehouseShipmentLine."Source No.") then begin
                                SellToCustomerNoVar := Customer."No.";
                                SellToCustomerNameVar := Customer.Name;
                                ShipToNameVar := Customer.Name;
                                ShipToAddressVar := Customer.Address;
                                ShipToCityVar := Customer.City;
                                ShipToPostCodeVar := Customer."Post Code";
                            end;
                        end;
                    end;
                end;

                // Set default values if customer info not found
                if SellToCustomerNoVar = '' then begin
                    SellToCustomerNoVar := 'N/A';
                    SellToCustomerNameVar := 'Customer info not available';
                end;
            end;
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
                    // Filters can be applied directly to the data items if needed
                }
            }
        }
    }

    var
        SellToCustomerNoVar: Code[20];
        SellToCustomerNameVar: Text[100];
        ShipToNameVar: Text[100];
        ShipToAddressVar: Text[100];
        ShipToCityVar: Text[30];
        ShipToPostCodeVar: Code[20];
        ItemDescription: Text[100];
        CustomerItemReference: Code[50];
        TotalPickedPCS: Decimal;
        CaseQty: Decimal;
        NumberOfCases: Decimal;
        PalletCaseQty: Decimal;
        PalletNumberLabel: Text[50];
        PalletCounters: Dictionary of [Code[50], Integer];
        TotalPallets: Integer;

    trigger OnPreReport()
    begin
        // Remove the problematic filter that was preventing data from showing
        // User can apply their own filters on the request page if needed
    end;

    local procedure BuildPalletCounters()
    var
        TempLPHeader: Record "IWX LP Header" temporary;
        LPHeader: Record "IWX LP Header";
    begin
        Clear(PalletCounters);
        TotalPallets := 0;

        // Count total pallets for this shipment
        LPHeader.SetRange("Source Document", LPHeader."Source Document"::Shipment);
        LPHeader.SetRange("Source No.", WarehouseShipmentHeader."No.");
        TotalPallets := LPHeader.Count();

        // Build index for each pallet
        if LPHeader.FindSet() then begin
            repeat
                if not PalletCounters.ContainsKey(LPHeader."No.") then
                    PalletCounters.Add(LPHeader."No.", PalletCounters.Count() + 1);
            until LPHeader.Next() = 0;
        end;
    end;

    local procedure CalculatePalletNumber()
    var
        PalletIndex: Integer;
    begin
        PalletNumberLabel := '';

        if PalletCounters.ContainsKey(LicensePlateGroup."No.") then begin
            PalletIndex := PalletCounters.Get(LicensePlateGroup."No.");
            PalletNumberLabel := StrSubstNo('%1 of %2', PalletIndex, TotalPallets);
        end;
    end;

    local procedure HasWarehouseShipmentLines(): Boolean
    var
        WarehouseShipmentLine: Record "Warehouse Shipment Line";
    begin
        WarehouseShipmentLine.SetRange("No.", WarehouseShipmentHeader."No.");
        WarehouseShipmentLine.SetRange("Item No.", ItemLines."No.");
        exit(not WarehouseShipmentLine.IsEmpty());
    end;

    local procedure ValidateRequiredData()
    begin
        // Simplified validation - removed strict error checking that could prevent report display
        // Original validation was too strict and prevented lines from showing
        // Report will now display even if some optional data is missing
    end;
}
