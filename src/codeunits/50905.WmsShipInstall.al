codeunit 50905 "WMS Ship Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        AddReportToReportSelections();
    end;

    local procedure AddReportToReportSelections()
    var
        ReportSelections: Record "Report Selections";
    begin
        // Add the report to Report Selections for Sales Shipment if it doesn't already exist
        // This runs per company to ensure proper company context for Report Selections table
        if not ReportSelections.WritePermission then
            exit; // Skip if no write permission

        ReportSelections.SetRange(Usage, ReportSelections.Usage::"S.Shipment");
        ReportSelections.SetRange("Report ID", Report::"WMS Sales Shipment per LP");
        if not ReportSelections.FindFirst() then begin
            ReportSelections.Init();
            ReportSelections.Usage := ReportSelections.Usage::"S.Shipment";
            ReportSelections.Sequence := '1';
            ReportSelections."Report ID" := Report::"WMS Sales Shipment per LP";
            ReportSelections."Report Caption" := 'WMS Sales Shipment per License Plate';
            if ReportSelections.Insert(true) then; // Use Insert(true) to run triggers
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Application System Constants", 'OnAfterGetApplicationVersion', '', false, false)]
    local procedure OnAfterGetApplicationVersion()
    begin
        // This event can be used for post-installation setup if needed
    end;
}
