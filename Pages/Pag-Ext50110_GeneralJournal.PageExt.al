pageextension 50110 GenJnlExt extends "General Journal"
{
    actions
    {
        addlast(Processing)
        {
            action(EpicorSAImport)
            {
                Caption = 'Epicor SA Import';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                begin
                    EpicorSAImport.GetJnlInfo(Rec."Journal Template Name", Rec."Journal Batch Name");
                    EpicorSAImport.Run();
                    CurrPage.Update();
                end;
            }

            action(EpicorSLImport)
            {
                Caption = 'Epicor SL Import';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                begin
                    EpicorSLImport.GetJnlInfo(Rec."Journal Template Name", Rec."Journal Batch Name");
                    EpicorSLImport.Run();
                    CurrPage.Update();
                end;
            }

            action(GLImport)
            {
                Caption = 'GL Import';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                begin
                    GLImport.GetJnlInfo(Rec."Journal Template Name", Rec."Journal Batch Name");
                    GLImport.Run();
                    CurrPage.Update();
                end;
            }

            action(UpdateJournalPayToVendor)
            {
                Caption = 'Update Bill-to/Pay-to No.';
                ApplicationArea = All;
                Image = UpdateDescription;
                ToolTip = 'Run the vendor Bill-to/Pay-to No. update report with the current journal template and batch preselected.';

                trigger OnAction()
                var
                    GenJournalLine: Record "Gen. Journal Line";
                begin
                    CurrPage.SaveRecord();
                    Rec.TestField("Journal Template Name");
                    Rec.TestField("Journal Batch Name");
                    GenJournalLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    GenJournalLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    Report.RunModal(Report::"FC Update Journal Pay-to No.", true, false, GenJournalLine);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        EpicorSAImport: XmlPort Epicor_SAImport;
        EpicorSLImport: XmlPort Epicor_SLImport;
        GLImport: XmlPort GL_Import;
}