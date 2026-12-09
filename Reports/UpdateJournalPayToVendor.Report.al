report 50101 "FC Update Journal Pay-to No."
{
    Caption = 'Update Journal Bill-to/Pay-to No.';
    ApplicationArea = All;
    UsageCategory = Tasks;
    ProcessingOnly = true;

    dataset
    {
        dataitem(GenJournalLine; "Gen. Journal Line")
        {
            DataItemTableView = sorting("Journal Template Name", "Journal Batch Name", "Line No.") where("Account Type" = const(Vendor), "Account No." = filter(<> ''));
            RequestFilterFields = "Journal Template Name", "Journal Batch Name", "Account No.";

            trigger OnPreDataItem()
            var
                Vendor: Record Vendor;
            begin

                if FindSet(true) then begin

                    repeat
                        IF Vendor.Get("Account No.") Then begin
                            if Vendor."Pay-to Vendor No." <> '' then begin
                                Validate("Bill-to/Pay-to No.", Vendor."Pay-to Vendor No.");
                                Modify(true);
                                UpdatedLineCount += 1;
                            end;
                        end;
                    until Next() = 0;


                    CurrReport.Break();
                end;
            end;
        }
    }

    requestpage
    {
        AboutTitle = 'Update vendor journal lines';
        AboutText = 'Copies the vendor No. matching Account No. into Bill-to/Pay-to No., replacing any existing value. Only vendor account lines with a nonblank Account No. are processed. Set journal template and batch filters to limit the update; blank filters include all templates and batches. This does not use the vendor Pay-to Vendor No. or change Account No.';
    }

    trigger OnPreReport()
    begin
        UpdatedLineCount := 0;

    end;

    trigger OnPostReport()
    begin
        if GuiAllowed() then
            Message(UpdatedLinesMsg, UpdatedLineCount);
    end;

    var
        UpdatedLineCount: Integer;
        UpdatedLinesMsg: Label 'Updated Bill-to/Pay-to No. on %1 general journal line(s).', Comment = '%1 = number of changed journal lines';
        Window: Dialog;
        Counter: Integer;
}
