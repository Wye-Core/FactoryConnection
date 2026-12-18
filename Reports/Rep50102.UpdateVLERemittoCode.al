report 50102 "Update VLE Remit-to Code"
{
    ApplicationArea = All;
    Caption = 'Update VLE Remit-to Code';
    UsageCategory = Tasks;
    processingonly = true;
    permissions = TableData Vendor = rim,
                  tabledata "Vendor Ledger Entry" = rim,
                  tabledata "Remit Address" = rim;

    dataset
    {
        dataitem(Vendor; Vendor)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.";
            trigger OnpreDataItem()
            begin
                Window.Update(2, Count);
            end;

            trigger OnAfterGetRecord()
            begin
                Counter += 1;
                Window.Update(1, Counter);

                VendRemitAddr.SetRange("Vendor No.", Vendor."No.");
                IF VendRemitAddr.FindFirst() THEN Begin
                    VendLedgEntry.SetRange("Vendor No.", Vendor."No.");
                    VendLedgEntry.SetRange(Open, true);
                    IF VendLedgEntry.FindFirst() THEN BEGIN
                        repeat
                            VendLedgEntry."Remit-to Code" := VendRemitAddr.Code;
                            VendLedgEntry.Modify;
                        until VendLedgEntry.Next() = 0;
                    END;
                End

            end;
        }

    }


    trigger OnpreReport()
    begin
        Counter := 0;
        Window.Open('Processing VLE Remit-to Code Updates...\ Processing #1#### of #2####');
    end;

    trigger OnPostReport()
    begin
        Window.Close;
    end;

    var
        VendLedgEntry: Record "Vendor Ledger Entry";
        VendRemitAddr: Record "Remit Address";
        Window: Dialog;
        Counter: Integer;
}
