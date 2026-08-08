codeunit 50013 "Sales E-Invoice"
{
    Permissions = tabledata "Sales Invoice Header" = rm,
                  tabledata "Sales Cr.Memo Header" = rm;
    trigger OnRun()
    begin
        CreateEInvoiceToken();

    end;

    var
        TestDate: Date;
        //EWaySetup:Record "E-Invoice Setup2";
        TemBlob: Codeunit "Temp Blob";
        EWaySetup: Record 50091;
        JSonMgt: Codeunit 50014;
        RequestText: text;
        InStream: InStream;
        OutStream: OutStream;
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;

        RecCust: Record 18;
        GSTPay: Text;
        SalesInvHeader: Record 112;
        SalesInvLine: Record 113;
        ComInfo: Record 79;
        RecLocation: Record 14;
        RecState: Record State;
        SupplierGSTINNo: Code[40];
        SupplierName: Text;
        SupplierAdd1: Text;
        SupplierAdd2: Text;
        SupplierCity: Text;
        SupplierPinCode: Text;
        SupplierStateDesc: Text;
        SupplierPhNo: Text;
        SupplierEmail: Text;
        ExpType: Text;
        Port: Text;
        ShipBillNo: Text;
        ShipBillDate: Text;
        InvForCur: Decimal;
        CurrencyCode: Text;
        CountryCode: Text;
        CustGstin: Text;
        TrdName: Text;
        BillAdd1: Text;
        BillAdd2: Text;
        BillCity: Text;
        BillPostCode: Text;
        State1: Record State;
        StateCode: Text;
        Contact: Record 5050;
        Ph: Text;
        Em: Text;
        ShipState: Record State;
        ShipStateCode: Code[10];
        ShipToAddr: Record 222;
        Gstin: Text;
        ShipTrdNm: Text;
        ShipBno: Text;
        ShipBnm: Text;
        ShipDst: Text;
        ShipPin: Text;
        StateBuff: Record State;
        ShipStcd: Text;
        ShipPh: Text;
        ShipEmail: Text;
        GSTLedgerEntry: Record "GST Ledger Entry";
        Total_assVal: Decimal;
        CGSTvalue: Decimal;
        SGSTvalue: Decimal;
        IGSTvalue: Decimal;
        StateCessValue: Decimal;
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
        cessValue: Decimal;
        GSTComponent: Record "GST Component Distribution";                           //16405; 
        StCesVal: Decimal;
        SalesInvoiceLine: Record 113;
        AssVal: Decimal;
        TotGSTAmt: Decimal;
        Disc: Decimal;
        OtherCrg: Decimal;
        CurrExchRate: Record 330;
        CGSTRate: Decimal;
        SGSTRate: Decimal;
        IGSTRate: Decimal;
        CesRt: Decimal;
        CesNonAdval: Decimal;
        StateCes: Decimal;
        CGSTAmt: Decimal;
        SGSTAmt: Decimal;
        IGSTAmt: Decimal;
        CesAmt: Decimal;
        CesNonAdAmt: Decimal;
        StCesAmt: Decimal;
        AssValAmt: Decimal;
        TotalGSTAmt: Decimal;
        Cust: Record 18;
        CGSTLineAmt: Decimal;
        SGSTLineAmt: Decimal;
        IGSTLineAmt: Decimal;
        BatchText: Text;
        Sr: Integer;
        AssVal2: Decimal;
        FileManagement: Codeunit 419;
        QRCodeFileName: Text;
        DateText: Text;
        TaxableAmount: Decimal;
        Cgst1: Decimal;
        Sgst1: Decimal;
        Igst1: Decimal;
        PFAmt: Decimal;
        fREIGHT: Decimal;
        SalesInvoiceLine1: Record 113;
        Disc1: Decimal;
        DetailedGSTLedgerEntry2: Record "Detailed GST Ledger Entry";
        Packing: Decimal;
    //ewaybill: Record 50384;
    procedure GetEInvoice(SalesInvoiceHeader: Record 112)
    var
        SGSTvalue1: Decimal;
        CGSTvalue1: Decimal;
        IGSTvalue1: Decimal;
        State2: Record State;
        Base64Convert: Codeunit "Base64 Convert";
        //IBarCodeProvider: Interface "Barcode Provider";
        DescText: Text;
        SIL2: Record 113;
        TempBlob: Codeunit "Temp Blob";
        BlobOutStr: OutStream;
        FieldRef: FieldRef;
        QRCodeInput: Text;
        QRCodeFileName: Text;
        intYear: Integer;
        intMonth: Integer;
        intDay: Integer;
        DateValue: Date;
        TotInvVal: Decimal;
        TotLineAmt: Decimal;
        QRGenerator: Codeunit "QR Generator";
    begin
        CreateEInvoiceToken();
        EWaySetup.GET;
        ComInfo.GET;
        IF RecLocation.GET(SalesInvoiceHeader."Location Code") THEN BEGIN
            SupplierGSTINNo := RecLocation."GST Registration No.";
            SupplierName := RecLocation.Name;
            SupplierAdd1 := RecLocation.Address;
            SupplierAdd2 := RecLocation."Address 2";
            SupplierCity := RecLocation.City;
            SupplierPinCode := COPYSTR(RecLocation."Post Code", 1, 6);
            RecState.GET(RecLocation."State Code");
            SupplierStateDesc := RecState."State Code (GST Reg. No.)"; //
            SupplierPhNo := COPYSTR(RecLocation."Phone No.", 1, 10);
            SupplierEmail := COPYSTR(RecLocation."E-Mail", 1, 50);
        END;
        //WITH SalesInvoiceHeader DO BEGIN
        IF RecCust.GET(SalesInvoiceHeader."Sell-to Customer No.") THEN;
        CustGstin := RecCust."GST Registration No.";
        IF CustGstin = '' THEN
            CustGstin := SalesInvoiceHeader."Customer GST Reg. No.";

        TrdName := SalesInvoiceHeader."Bill-to Name";
        BillAdd1 := SalesInvoiceHeader."Bill-to Address";
        BillAdd2 := SalesInvoiceHeader."Bill-to Address 2";
        BillCity := SalesInvoiceHeader."Bill-to City";
        BillPostCode := COPYSTR(SalesInvoiceHeader."Bill-to Post Code", 1, 6);
        SalesInvLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        SalesInvLine.SETRANGE(Type, SalesInvLine.Type::Item);
        IF SalesInvLine.FINDFIRST THEN
            IF SalesInvLine."GST Place of Supply" = SalesInvLine."GST Place of Supply"::"Bill-to Address" THEN BEGIN
                IF NOT (SalesInvoiceHeader."GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                    SalesInvoiceHeader.TESTFIELD("GST Bill-to State Code");
                    State1.GET(SalesInvoiceHeader."GST Bill-to State Code");
                    StateCode := State1."State Code (GST Reg. No.)";
                END ELSE
                    StateCode := '';
                IF Contact.GET(SalesInvoiceHeader."Bill-to Contact No.") THEN BEGIN
                    Ph := COPYSTR(Contact."Phone No.", 1, 10);
                    Em := COPYSTR(Contact."E-Mail", 1, 50);
                END ELSE BEGIN
                    Ph := '';
                    Em := '';
                END;
            END ELSE
                IF SalesInvLine."GST Place of Supply" = SalesInvLine."GST Place of Supply"::"Ship-to Address" THEN BEGIN
                    IF NOT (SalesInvoiceHeader."GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                        ShipState.GET(SalesInvoiceHeader."GST Ship-to State Code");
                        StateCode := ShipState."State Code (GST Reg. No.)";
                    END ELSE
                        StateCode := '';
                    IF ShipToAddr.GET(SalesInvoiceHeader."Sell-to Customer No.", SalesInvoiceHeader."Ship-to Code") THEN BEGIN
                        Ph := COPYSTR(ShipToAddr."Phone No.", 1, 10);
                        Em := COPYSTR(ShipToAddr."E-Mail", 1, 50);
                    END ELSE BEGIN
                        Ph := '';
                        Em := '';
                    END;
                END ELSE BEGIN
                    StateCode := '';
                    Ph := '';
                    Em := '';
                END;
        //END;

        IF (SalesInvoiceHeader."Ship-to Code" <> '') THEN BEGIN
            // WITH SalesInvoiceHeader DO BEGIN
            ShipToAddr.GET(SalesInvoiceHeader."Sell-to Customer No.", SalesInvoiceHeader."Ship-to Code");
            IF ShipToAddr."GST Registration No." <> '' THEN
                Gstin := ShipToAddr."GST Registration No."
            ELSE BEGIN
                IF Cust.GET(SalesInvoiceHeader."Sell-to Customer No.") THEN;
                Gstin := Cust."GST Registration No.";
            END;
            ShipTrdNm := SalesInvoiceHeader."Ship-to Name";
            ShipBno := SalesInvoiceHeader."Ship-to Address";
            ShipBnm := SalesInvoiceHeader."Ship-to Address 2";
            IF SalesInvoiceHeader."Ship-to Code" <> '' THEN BEGIN
                IF ShipToAddr.GET(SalesInvoiceHeader."Ship-to Code") THEN
                    ShipDst := ShipToAddr.City ELSE
                    ShipDst := SalesInvoiceHeader."Ship-to City"
            END;
            ShipPin := COPYSTR(SalesInvoiceHeader."Ship-to Post Code", 1, 6);
            StateBuff.GET(SalesInvoiceHeader."GST Ship-to State Code");
            ShipStcd := StateBuff."State Code (GST Reg. No.)";
            ShipPh := COPYSTR(ShipToAddr."Phone No.", 1, 10);
            ShipEmail := COPYSTR(ShipToAddr."E-Mail", 1, 50);
            //END;
        END
        ELSE BEGIN
            //WITH SalesInvoiceHeader DO BEGIN
            IF Cust.GET(SalesInvoiceHeader."Sell-to Customer No.") THEN;
            Gstin := Cust."GST Registration No.";

            ShipTrdNm := SalesInvoiceHeader."Ship-to Name";
            ShipBno := SalesInvoiceHeader."Ship-to Address";
            ShipBnm := SalesInvoiceHeader."Ship-to Address 2";
            ShipDst := SalesInvoiceHeader."Ship-to City";
            ShipPin := COPYSTR(SalesInvoiceHeader."Ship-to Post Code", 1, 6);
            IF StateBuff.GET(Cust."State Code") THEN
                ShipStcd := StateBuff."State Code (GST Reg. No.)";
            ShipPh := COPYSTR(Cust."Phone No.", 1, 10);
            ShipEmail := COPYSTR(Cust."E-Mail", 1, 50);
            //END;
        END;
        GSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                CGSTvalue1 += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            CGSTvalue1 := 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                SGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            SGSTvalue1 := 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                IGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            IGSTvalue1 := 0;

        StateCessValue := 0;
        GSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN
            REPEAT
                StateCessValue += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;

        DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST %" > 0 THEN
                    cessValue += ABS(DetailedGSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
                    StCesVal += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END;

        TotGSTAmt := 0;
        TotLineAmt := 0;
        Disc := 0;
        OtherCrg := 0;
        SalesInvoiceHeader.CALCFIELDS(SalesInvoiceHeader.Amount);  //Himanshu 221225//"Amount to Customer"
        SalesInvoiceLine.RESET;
        SalesInvoiceLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        IF SalesInvoiceLine.FINDSET THEN BEGIN
            REPEAT
                TotLineAmt += SalesInvoiceLine."Line Amount";
                //SalesInvoiceLine."Total GST Amount"; //Himanshu 221225
                Disc1 += SalesInvoiceLine."Inv. Discount Amount";
                OtherCrg += SalesInvoiceLine."Pmt. Discount Amount";  //Himanshu 221225//"Charges To Customer"
            UNTIL SalesInvoiceLine.NEXT = 0;
        END;
        TotGSTAmt += CGSTvalue1 + SGSTvalue1 + IGSTvalue1 + StateCessValue + cessValue; //Himanshu 221225
        AssVal := 0;
        AssVal2 := 0;
        SalesInvoiceLine.RESET();
        SalesInvoiceLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        //SalesInvoiceLine.SETFILTER("Total GST Amount", '<>%1', 0);  //Himanshu 221225
        IF SalesInvoiceLine.FINDSET() THEN BEGIN
            REPEAT
                AssVal += SalesInvoiceLine.Amount;  //Himanshu 221225//"GST Base Amount"
            UNTIL SalesInvoiceLine.NEXT() = 0;
        END;

        SalesInvoiceLine.RESET();
        SalesInvoiceLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        IF SalesInvoiceLine.FINDSET() THEN BEGIN
            REPEAT
                AssVal2 += SalesInvoiceLine."Line Amount" - SalesInvoiceLine."Inv. Discount Amount";        //+ SalesInvoiceLine."Charges To Customer"; //Himanshu 221225
            UNTIL SalesInvoiceLine.NEXT() = 0;
        END;
        // Dps
        fREIGHT := 0;
        SalesInvoiceLine1.RESET();
        SalesInvoiceLine1.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        SalesInvoiceLine1.SETRANGE(Type, SalesInvoiceLine1.Type::"Charge (Item)");
        SalesInvoiceLine1.SETFILTER("No.", 'FREIGHT O');
        IF SalesInvoiceLine1.FINDFIRST() THEN
            fREIGHT := SalesInvoiceLine1.Amount;

        Packing := 0;
        SalesInvoiceLine1.RESET();
        SalesInvoiceLine1.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        SalesInvoiceLine1.SETRANGE(Type, SalesInvoiceLine1.Type::"Charge (Item)");
        SalesInvoiceLine1.SETFILTER("No.", 'PACKING');
        IF SalesInvoiceLine1.FINDFIRST THEN
            Packing := SalesInvoiceLine1.Amount;

        // JSonMgt.StartJSon;
        JSonMgt.Initialize();
        JSonMgt.AddToJSon('userGstin', SupplierGSTINNo);
        JSonMgt.AddToJSonRaw('pobCode', 'null');
        JSonMgt.AddToJSon('supplyType', 'O');
        IF CheckState(SalesInvoiceHeader."No.") THEN
            JSonMgt.AddToJSon('ntr', 'Intra')
        ELSE
            JSonMgt.AddToJSon('ntr', 'Inter');
        IF SalesInvoiceHeader."Invoice Type" = SalesInvoiceHeader."Invoice Type"::"Debit Note" THEN
            JSonMgt.AddToJSon('docType', 'D')
        ELSE
            JSonMgt.AddToJSon('docType', 'RI');
        IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Unregistered THEN
            JSonMgt.AddToJSon('catg', 'B2CS')
        ELSE
            IF (SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::"Deemed Export") OR (SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::"SEZ Unit") OR (SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export) THEN
                JSonMgt.AddToJSon('catg', 'EXWOP')
            ELSE
                JSonMgt.AddToJSon('catg', 'B2B');
        JSonMgt.AddToJSon('dst', 'O');

        IF SalesInvoiceHeader."Ship-to Code" <> '' THEN
            JSonMgt.AddToJSon('trnTyp', 'Bill To - Ship To')
        ELSE
            JSonMgt.AddToJSon('trnTyp', 'REG');
        JSonMgt.AddToJSon('no', SalesInvoiceHeader."No.");
        JSonMgt.AddToJSon('dt', FORMAT(SalesInvoiceHeader."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'));
        JSonMgt.AddToJSonRaw('refinum', 'null');
        JSonMgt.AddToJSonRaw('refidt', 'null');
        IF Cust.GET(SalesInvoiceHeader."Sell-to Customer No.") THEN;
        IF State2.GET(Cust."State Code") THEN;
        IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export THEN //added by amit
            JSonMgt.AddToJSon('pos', '96') ELSE
            JSonMgt.AddToJSon('pos', State2."State Code (GST Reg. No.)"); //'07'
        JSonMgt.AddToJSonRaw('diffprcnt', 'null');
        JSonMgt.AddToJSonRaw('etin', 'null');
        JSonMgt.AddToJSon('rchrg', 'N');
        JSonMgt.AddToJSon('sgstin', SupplierGSTINNo);
        JSonMgt.AddToJSon('strdNm', SupplierName);
        JSonMgt.AddToJSon('slglNm', SupplierName);
        JSonMgt.AddToJSon('sbnm', SupplierAdd1);
        IF SupplierAdd2 <> '' THEN
            JSonMgt.AddToJSon('sflno', SupplierAdd2)
        ELSE
            JSonMgt.AddToJSon('sflno', 'SupplierAdd2');

        JSonMgt.AddToJSon('sloc', SupplierCity);
        JSonMgt.AddToJSon('sdst', '');
        JSonMgt.AddToJSon('sstcd', SupplierStateDesc);//);
        JSonMgt.AddToJSon('spin', SupplierPinCode);
        JSonMgt.AddToJSon('sph', SupplierPhNo);
        JSonMgt.AddToJSon('sem', SupplierEmail);
        IF (SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Unregistered) OR (SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export) THEN ///ADDED BY AMIT
            JSonMgt.AddToJSon('bgstin', 'URP')
        ELSE
            JSonMgt.AddToJSon('bgstin', CustGstin);
        JSonMgt.AddToJSon('btrdNm', TrdName);
        JSonMgt.AddToJSon('blglNm', TrdName);
        JSonMgt.AddToJSon('bbnm', BillAdd1);
        IF BillAdd2 <> '' THEN
            JSonMgt.AddToJSon('bflno', BillAdd2)
        ELSE
            JSonMgt.AddToJSon('bflno', 'null');
        JSonMgt.AddToJSon('bloc', SupplierCity);
        JSonMgt.AddToJSon('bdst', '');
        IF State2.GET(Cust."State Code") THEN;

        IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export THEN ///ADDED BY AMIT
            JSonMgt.AddToJSon('bstcd', '96') ELSE
            JSonMgt.AddToJSon('bstcd', State2."State Code (GST Reg. No.)");
        IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export THEN ///ADDED BY AMIT
            JSonMgt.AddToJSon('bpin', '999999') ELSE
            JSonMgt.AddToJSon('bpin', BillPostCode);
        IF Ph <> '' THEN
            JSonMgt.AddToJSon('bph', Ph)
        ELSE
            JSonMgt.AddToJSonRaw('bph', 'null');
        IF Em <> '' THEN
            JSonMgt.AddToJSon('bem', Em)
        ELSE
            JSonMgt.AddToJSonRaw('bem', 'null');
        JSonMgt.AddToJSonRaw('dgstin', 'null');
        JSonMgt.AddToJSonRaw('dtrdNm', 'null');
        JSonMgt.AddToJSonRaw('dlglNm', 'null');
        JSonMgt.AddToJSonRaw('dbnm', 'null');
        JSonMgt.AddToJSonRaw('dflno', 'null');
        JSonMgt.AddToJSonRaw('dloc', 'null');
        JSonMgt.AddToJSonRaw('ddst', 'null');
        JSonMgt.AddToJSonRaw('dstcd', 'null');
        JSonMgt.AddToJSonRaw('dpin', 'null');
        JSonMgt.AddToJSonRaw('dph', 'null');
        JSonMgt.AddToJSonRaw('dem', 'null');
        IF SalesInvoiceHeader."Ship-to Code" = '' THEN BEGIN
            JSonMgt.AddToJSonRaw('togstin', 'null');
            JSonMgt.AddToJSonRaw('totrdNm', 'null');
            JSonMgt.AddToJSonRaw('tolglNm', 'null');
            JSonMgt.AddToJSonRaw('tobnm', 'null');
            JSonMgt.AddToJSonRaw('toflno', 'null');
            JSonMgt.AddToJSonRaw('toloc', 'null');
            JSonMgt.AddToJSonRaw('todst', 'null');
            JSonMgt.AddToJSonRaw('tostcd', 'null');
            JSonMgt.AddToJSonRaw('topin', 'null');
            IF ShipPh <> '' THEN
                JSonMgt.AddToJSonRaw('toph', 'null')
            ELSE
                JSonMgt.AddToJSonRaw('toph', 'null');
            IF ShipEmail <> '' THEN
                JSonMgt.AddToJSonRaw('toem', 'null')
            ELSE
                JSonMgt.AddToJSonRaw('toem', 'null');
            JSonMgt.AddToJSonRaw('sbnum', 'null');
            JSonMgt.AddToJSonRaw('sbdt', 'null');
            JSonMgt.AddToJSonRaw('port', 'null');
            JSonMgt.AddToJSonRaw('expduty', 0);
            JSonMgt.AddToJSonRaw('cntcd', 'null');
            JSonMgt.AddToJSonRaw('forCur', 'null');
            JSonMgt.AddToJSonRaw('invForCur', 'null');
            JSonMgt.AddToJSon('taxSch', 'GST');

        END;
        IF SalesInvoiceHeader."Ship-to Code" <> '' THEN BEGIN
            IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export THEN //amit
                JSonMgt.AddToJSon('togstin', 'URP') ELSE
                JSonMgt.AddToJSon('togstin', Gstin);
            JSonMgt.AddToJSon('totrdNm', ShipTrdNm);
            JSonMgt.AddToJSon('tolglNm', ShipTrdNm);
            JSonMgt.AddToJSon('tobnm', ShipBno);
            IF ShipBnm <> '' THEN
                JSonMgt.AddToJSon('toflno', ShipBnm)
            ELSE
                JSonMgt.AddToJSon('toflno', 'null');
            JSonMgt.AddToJSon('toloc', ShipDst);
            JSonMgt.AddToJSon('todst', ShipDst);
            JSonMgt.AddToJSon('tostcd', ShipStcd);
            IF SalesInvoiceHeader."GST Customer Type" = SalesInvoiceHeader."GST Customer Type"::Export THEN //amit
                JSonMgt.AddToJSon('topin', '999999') ELSE
                JSonMgt.AddToJSon('topin', ShipPin);
            IF ShipPh <> '' THEN
                JSonMgt.AddToJSon('toph', ShipPh)
            ELSE
                JSonMgt.AddToJSonRaw('toph', 'null');
            IF ShipEmail <> '' THEN
                JSonMgt.AddToJSon('toem', ShipEmail)
            ELSE
                JSonMgt.AddToJSonRaw('toem', 'null');
            JSonMgt.AddToJSonRaw('sbnum', 'null');
            JSonMgt.AddToJSonRaw('sbdt', 'null');
            JSonMgt.AddToJSonRaw('port', 'null');
            JSonMgt.AddToJSonRaw('expduty', 0);
            JSonMgt.AddToJSonRaw('cntcd', 'null');
            JSonMgt.AddToJSonRaw('forCur', 'null');
            JSonMgt.AddToJSonRaw('invForCur', 'null');
            JSonMgt.AddToJSon('taxSch', 'GST')

        END;
        TotInvVal := TotLineAmt + TotGSTAmt + OtherCrg - Disc;
        JSonMgt.AddToJSonRaw('totinvval', ROUND(TotInvVal, 0.01, '='));  //Himanshu 221225 //SalesInvoiceHeader."Amount to Customer"
        JSonMgt.AddToJSonRaw('totdisc', 0);
        JSonMgt.AddToJSonRaw('totfrt', 'null');
        JSonMgt.AddToJSonRaw('totins', 'null');
        JSonMgt.AddToJSonRaw('totpkg', 'null');
        JSonMgt.AddToJSonRaw('totothchrg', 0);
        //JSonMgt.AddToJSonRaw('totothchrg', CalcTCSAmt(SalesInvoiceHeader."No."));
        IF AssVal <> 0 THEN
            JSonMgt.AddToJSonRaw('tottxval', ROUND(AssVal, 0.01, '='))
        ELSE
            JSonMgt.AddToJSonRaw('tottxval', ROUND(AssVal2, 0.01, '='));
        JSonMgt.AddToJSonRaw('totiamt', IGSTvalue1);
        JSonMgt.AddToJSonRaw('totcamt', CGSTvalue1);
        JSonMgt.AddToJSonRaw('totsamt', SGSTvalue1);
        JSonMgt.AddToJSonRaw('totcsamt', cessValue);
        JSonMgt.AddToJSonRaw('totstcsamt', StateCessValue);
        JSonMgt.AddToJSonRaw('rndOffAmt', '0');
        JSonMgt.AddToJSon('sec7act', 'N');
        JSonMgt.AddToJSonRaw('invStDt', 'null');
        JSonMgt.AddToJSonRaw('invEndDt', 'null');
        JSonMgt.AddToJSonRaw('invRmk', 'null');
        JSonMgt.AddToJSonRaw('omon', 'null');
        JSonMgt.AddToJSonRaw('odty', 'null');
        JSonMgt.AddToJSonRaw('oinvtyp', 'null');
        JSonMgt.AddToJSonRaw('octin', 'null');
        JSonMgt.AddToJSonRaw('userIRN', 'null');
        JSonMgt.AddToJSonRaw('payNm', 'null');
        JSonMgt.AddToJSonRaw('acctdet', 'null');
        JSonMgt.AddToJSonRaw('mode', 'null');
        JSonMgt.AddToJSonRaw('ifsc', 'null');
        JSonMgt.AddToJSonRaw('payTerm', 'null');
        JSonMgt.AddToJSonRaw('payInstr', 'null');
        JSonMgt.AddToJSonRaw('crTrn', 'null');
        JSonMgt.AddToJSonRaw('dirDr', 'null');
        JSonMgt.AddToJSonRaw('crDay', 'null');
        JSonMgt.AddToJSonRaw('balAmt', 'null');
        JSonMgt.AddToJSonRaw('paidAmt', 'null');
        JSonMgt.AddToJSonRaw('payDueDt', 'null');
        JSonMgt.AddToJSonRaw('transId', 'null');
        JSonMgt.AddToJSon('subSplyTyp', 'Supply');
        JSonMgt.AddToJSonRaw('subSplyDes', 'null');
        JSonMgt.AddToJSonRaw('kdrefinum', 'null');
        JSonMgt.AddToJSonRaw('kdrefidt', 'null');
        JSonMgt.AddToJSonRaw('transMode', 'null');
        JSonMgt.AddToJSonRaw('vehTyp', 'null');
        JSonMgt.AddToJSonRaw('transDist', 'null');
        JSonMgt.AddToJSonRaw('transName', 'null');
        JSonMgt.AddToJSonRaw('transDocNo', 'null');
        JSonMgt.AddToJSonRaw('transdocdate', 'null');
        JSonMgt.AddToJSonRaw('vehNo', 'null');
        JSonMgt.AddToJSonRaw('clmrfnd', 'null');
        JSonMgt.AddToJSonRaw('rfndelg', 'null');
        JSonMgt.AddToJSonRaw('boef', 'null');
        JSonMgt.AddToJSonRaw('fy', 'null');
        JSonMgt.AddToJSonRaw('refnum', 'null');
        JSonMgt.AddToJSonRaw('pdt', 'null');
        JSonMgt.AddToJSonRaw('ivst', 'null');
        JSonMgt.AddToJSonRaw('cptycde', 'null');
        JSonMgt.AddToJSon('gen1', 'abcd');
        JSonMgt.AddToJSon('gen2', 'abcd');
        JSonMgt.AddToJSon('gen3', 'abcd');
        JSonMgt.AddToJSon('gen4', 'abcd');
        JSonMgt.AddToJSon('gen5', 'abcd');
        JSonMgt.AddToJSon('gen6', 'abcd');
        JSonMgt.AddToJSon('gen7', 'abcd');
        JSonMgt.AddToJSon('gen8', 'abcd');
        JSonMgt.AddToJSon('gen9', 'abcd');
        JSonMgt.AddToJSon('gen10', 'abcd');
        JSonMgt.AddToJSon('gen11', 'abcd');
        JSonMgt.AddToJSon('gen12', 'abcd');
        JSonMgt.AddToJSon('gen13', 'abcd');
        JSonMgt.AddToJSon('gen14', 'abcd');
        JSonMgt.AddToJSon('gen15', 'abcd');
        JSonMgt.AddToJSon('gen16', 'abcd');
        JSonMgt.AddToJSon('gen17', 'abcd');
        JSonMgt.AddToJSon('gen18', 'abcd');
        JSonMgt.AddToJSon('gen19', 'abcd');
        JSonMgt.AddToJSon('gen20', 'abcd');
        JSonMgt.AddToJSon('gen21', 'abcd');
        JSonMgt.AddToJSon('gen22', 'abcd');
        JSonMgt.AddToJSon('gen23', 'abcd');
        JSonMgt.AddToJSon('gen24', 'abcd');
        JSonMgt.AddToJSon('gen25', 'abcd');
        JSonMgt.AddToJSon('gen26', 'abcd');
        JSonMgt.AddToJSon('gen27', 'abcd');
        JSonMgt.AddToJSon('gen28', 'abcd');
        JSonMgt.AddToJSon('gen29', 'abcd');
        JSonMgt.AddToJSon('gen30', 'abcd');
        JSonMgt.AddToJSon('pobewb', 'null');
        JSonMgt.AddToJSon('Pobret', 'null');
        JSonMgt.AddToJSon('tcsrt', 'null');
        JSonMgt.AddToJSon('tcsamt', '0');
        JSonMgt.AddToJSon('pretcs', '0');
        JSonMgt.AddToJSon('genIrn', 'true');
        JSonMgt.AddToJSon('genewb', 'N');
        JSonMgt.AddToJSon('signedDataReq', 'true');

        Sr := 0;
        SalesInvLine.RESET;
        SalesInvLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
        SalesInvLine.SETFILTER("No.", '<>%1', '6905051');
        SalesInvLine.SETFILTER(Quantity, '<>%1', 0);
        // SalesInvLine.SETFILTER("No.",'<>%1','41-22-1200');
        IF SalesInvLine.FINDFIRST THEN BEGIN
            JSonMgt.StartJsonArray2('itemList');  //himanshu18032026
            REPEAT
                Sr += 1;
                SIL2.RESET;
                SIL2.SETRANGE("Document No.", SalesInvLine."Document No.");
                SIL2.SETRANGE(SIL2.Type, SIL2.Type::Item);
                IF SIL2.FINDFIRST THEN
                    DescText := SIL2.Description;

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    CGSTRate := DetailedGSTLedgerEntry."GST %";
                    CGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END ELSE BEGIN
                    CGSTRate := 0;
                    CGSTLineAmt := 0;
                END;

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    SGSTRate := DetailedGSTLedgerEntry."GST %";
                    SGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END ELSE BEGIN
                    SGSTRate := 0;
                    SGSTLineAmt := 0;
                END;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    IGSTRate := DetailedGSTLedgerEntry."GST %";
                    IGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END
                ELSE BEGIN
                    IGSTRate := 0;
                    IGSTLineAmt := 0;
                END;

                CesRt := 0;
                CesNonAdval := 0;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN
                    IF DetailedGSTLedgerEntry."GST %" > 0 THEN
                        CesRt := DetailedGSTLedgerEntry."GST %"
                    ELSE
                        CesNonAdval := ABS(DetailedGSTLedgerEntry."GST Amount");

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN
                    CesRt := DetailedGSTLedgerEntry."GST %";

                StateCes := 0;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesInvLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code");
                IF DetailedGSTLedgerEntry.FINDSET THEN
                    REPEAT
                        IF NOT (DetailedGSTLedgerEntry."GST Component Code" IN ['CGST', 'SGST', 'IGST', 'CESS', 'INTERCESS'])
                        THEN
                            IF GSTComponent.GET(DetailedGSTLedgerEntry."GST Component Code") THEN  //Himanshu 221225
                                StateCes := DetailedGSTLedgerEntry."GST %";
                    UNTIL DetailedGSTLedgerEntry.NEXT = 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");

                GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        CGSTAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    CGSTAmt := 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        SGSTAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    SGSTAmt := 0;
                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        IGSTAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    IGSTAmt := 0;

                CesAmt := 0;
                CesNonAdAmt := 0;
                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
                IF GSTLedgerEntry.FINDSET THEN
                    REPEAT
                        CesAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
                IF GSTLedgerEntry.FINDFIRST THEN
                    REPEAT
                        CesAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesInvLine."Document No.");
                GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN  //Himanshu 221225
                            StCesAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END;
                AssValAmt := 0;
                TotalGSTAmt := 0;
                Disc := 0;
                SalesInvoiceLine.SETRANGE("Document No.", SalesInvoiceHeader."No.");
                IF SalesInvoiceLine.FINDSET THEN BEGIN
                    REPEAT
                        AssValAmt += SalesInvoiceLine.Amount;  //Himanshu 221225
                        TotalGSTAmt += CGSTAmt + SGSTAmt + IGSTAmt + CesAmt + StCesAmt;                                   //SalesInvoiceLine."Total GST Amount";
                        Disc += SalesInvoiceLine."Inv. Discount Amount";
                    UNTIL SalesInvoiceLine.NEXT = 0;
                END;
                PFAmt := 0;

                AssValAmt := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesInvoiceHeader."Currency Code", AssVal, SalesInvoiceHeader."Currency Factor"), 0.01, '=');
                TotalGSTAmt := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesInvoiceHeader."Currency Code", TotGSTAmt, SalesInvoiceHeader."Currency Factor"), 0.01, '=');

                Disc := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesInvoiceHeader."Currency Code", Disc, SalesInvoiceHeader."Currency Factor"), 0.01, '=');

                JSonMgt.StartJSon;
                //JSonMgt.Initialize();
                JSonMgt.AddToJSonRaw('barcode', 'null');
                JSonMgt.AddToJSonRaw('bchExpDt', 'null');
                JSonMgt.AddToJSonRaw('bchWrDt', 'null');
                JSonMgt.AddToJSonRaw('bchnm', 'null');
                JSonMgt.AddToJSonRaw('camt', CGSTLineAmt);
                JSonMgt.AddToJSonRaw('cesNonAdval', '0');
                JSonMgt.AddToJSonRaw('stCesNonAdvl', '0');
                JSonMgt.AddToJSonRaw('crt', CGSTRate);
                JSonMgt.AddToJSonRaw('csamt', '0');
                JSonMgt.AddToJSonRaw('csrt', '0');
                JSonMgt.AddToJSonRaw('disc', SalesInvLine."Inv. Discount Amount");
                JSonMgt.AddToJSonRaw('freeQty', '0');
                JSonMgt.AddToJSon('hsnCd', SalesInvLine."HSN/SAC Code");
                JSonMgt.AddToJSonRaw('iamt', IGSTLineAmt);
                JSonMgt.AddToJSonRaw('irt', IGSTRate);
                JSonMgt.AddToJSonRaw('isServc', 'null');
                JSonMgt.AddToJSonRaw('itmgen1', 'null');
                JSonMgt.AddToJSonRaw('itmgen2', 'null');
                JSonMgt.AddToJSonRaw('itmgen3', 'null');
                JSonMgt.AddToJSonRaw('itmgen4', 'null');
                JSonMgt.AddToJSonRaw('itmgen5', 'null');
                JSonMgt.AddToJSonRaw('itmgen6', 'null');
                JSonMgt.AddToJSonRaw('itmgen7', 'null');
                JSonMgt.AddToJSonRaw('itmgen8', 'null');
                JSonMgt.AddToJSonRaw('itmgen9', 'null');
                JSonMgt.AddToJSonRaw('itmgen10', 'null');
                Clear(Igst1);
                Clear(Cgst1);
                Clear(Sgst1);
                DetailedGSTLedgerEntry2.RESET();
                DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesInvLine."Document No.");
                DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesInvLine."Line No.");
                DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesInvLine."No.");
                //DetailedGSTLedgerEntry2.SETFILTER("No.", '<>%1', SalesInvLine."No.");
                IF DetailedGSTLedgerEntry2.FINDSET THEN BEGIN
                    REPEAT
                        // GSTBaseAmt := ABS(
                        //     DetailedGSTLedgerEntry2."GST Base Amount");
                        CASE DetailedGSTLedgerEntry2."GST Component Code" OF
                            'CGST':
                                Cgst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");

                            'SGST':
                                Sgst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");

                            'IGST':
                                Igst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");
                        END;
                    UNTIL DetailedGSTLedgerEntry2.NEXT = 0;
                    // IF DetailedGSTLedgerEntry2.FINDFIRST THEN
                    JSonMgt.AddToJSonRaw('itmVal', (ABS(DetailedGSTLedgerEntry2."GST Base Amount") + Cgst1 + Igst1 + Sgst1)) // SalesInvLine."Total GST Amount"  //Himanshu 221225 //Abs(DetailedGSTLedgerEntry2."GST Amount")
                end ELSE
                    JSonMgt.AddToJSonRaw('itmVal', ROUND(SalesInvLine."Line Amount" - SalesInvLine."Inv. Discount Amount", 0.01, '='));  // + SalesInvLine."Charges To Customer" //Himanshu 221225
                //Sr+=1;
                JSonMgt.AddToJSon('num', Sr);
                JSonMgt.AddToJSonRaw('ordLineRef', 'null');
                JSonMgt.AddToJSonRaw('orgCntry', 'null');
                JSonMgt.AddToJSonRaw('othchrg', 'null');
                JSonMgt.AddToJSon('prdDesc', SalesInvLine.Description);
                JSonMgt.AddToJSon('prdSlNo', 'null');
                JSonMgt.AddToJSonRaw('preTaxVal', '0');
                JSonMgt.AddToJSonRaw('qty', SalesInvLine.Quantity);
                JSonMgt.AddToJSonRaw('rt', '0');
                JSonMgt.AddToJSonRaw('samt', SGSTLineAmt);
                JSonMgt.AddToJSonRaw('srt', SGSTRate);

                JSonMgt.AddToJSonRaw('stcsamt', '0');
                JSonMgt.AddToJSonRaw('stcsrt', '0');

                JSonMgt.AddToJSonRaw('sval', ROUND((SalesInvLine."Line Amount"), 0.01, '='));//(TaxableAmount)  //+ SalesInvLine."Charges To Customer" //Himanshu 221225
                JSonMgt.AddToJSonRaw('txp', 'null');

                DetailedGSTLedgerEntry2.RESET;
                DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesInvLine."Document No.");
                DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesInvLine."Line No.");
                DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesInvLine."No.");
                IF DetailedGSTLedgerEntry2.FINDFIRST THEN
                    JSonMgt.AddToJSonRaw('txval', ABS(DetailedGSTLedgerEntry2."GST Base Amount"))//TaxableAmount)
                ELSE
                    JSonMgt.AddToJSonRaw('txval', ROUND(((SalesInvLine."Line Amount") - SalesInvLine."Inv. Discount Amount"), 0.01, '='));//TaxableAmount)  //+ SalesInvLine."Charges To Customer"

                IF SalesInvLine.Type = SalesInvLine.Type::Item THEN BEGIN
                    IF SalesInvLine."Unit of Measure Code" = 'MT' THEN
                        JSonMgt.AddToJSon('unit', 'MTS')
                    ELSE
                        JSonMgt.AddToJSon('unit', SalesInvLine."Unit of Measure Code");
                END ELSE BEGIN
                    JSonMgt.AddToJSon('unit', 'OTH');
                END;
                JSonMgt.AddToJSonRaw('unitPrice', ROUND((SalesInvLine."Line Amount" - SalesInvLine."Inv. Discount Amount") / SalesInvLine.Quantity, 0.01));
                JSonMgt.EndJSon;
            UNTIL SalesInvLine.NEXT = 0;
        END;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invItmOtherDtls');
        JSonMgt.StartJSon;

        JSonMgt.AddToJSon('attNm', 'null');
        JSonMgt.AddToJSon('attVal', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invOthDocDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSon('url', 'null');
        JSonMgt.AddToJSon('docs', 'null');
        JSonMgt.AddToJSon('infoDtls', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invRefPreDtls');
        JSonMgt.StartJSon;

        JSonMgt.AddToJSonRaw('oinum', 'null');
        JSonMgt.AddToJSonRaw('oidt', 'null');
        JSonMgt.AddToJSonRaw('othRefNo', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invRefContDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSonRaw('raref', 'null');
        JSonMgt.AddToJSonRaw('radt', 'null');
        JSonMgt.AddToJSonRaw('tendref', 'null');
        JSonMgt.AddToJSonRaw('contref', 'null');
        JSonMgt.AddToJSonRaw('extref', 'null');
        JSonMgt.AddToJSonRaw('projref', 'null');
        JSonMgt.AddToJSonRaw('poref', 'null');
        JSonMgt.AddToJSonRaw('porefdt', 'null');
        // JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;
        JSonMgt.EndJSon;
        RequestText := JSonMgt.GetJSon();
        MESSAGE('%1', RequestText);

        //Himanshu 251225
        EWaySetup.GET();
        JSonMgt.UploadJSon2(EWaySetup."E- Invocie Url", RequestText, 'POST');
        Message('IRN API Call at %1', CurrentDateTime);
        MESSAGE('%1', RequestText);
        SalesInvoiceHeader."IRN Hash" := JSonMgt.ReadFirstJSonValue(RequestText, 'irn');
        SalesInvoiceHeader."Acknowledgement No." := JSonMgt.ReadFirstJSonValue(RequestText, 'ackNo');
        IF JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt') <> '' THEN BEGIN
            EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 1, 4));
            EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 6, 2));
            EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 9, 2));
            DateValue := DMY2DATE(intDay, intMonth, intYear);
            DateText := FORMAT(DateValue) + ' ' + FORMAT(TIME);
            EVALUATE(SalesInvoiceHeader."Acknowledgement Date", DateText);
            //SalesInvoiceHeader.Modify();
        END;
        //QRCodeFileName := JsonMgt.ReadFirstJsonValue(RequestText, 'signedQrCode');

        QRGenerator.GenerateQRCodeImage(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'), TempBlob);
        TempBlob.CreateOutStream(OutStream);
        //OutStream.Write(Base64Convert.ToBase64(QRCodeFileName));
        SalesInvoiceHeader.CalcFields("QR Code");
        TempBlob.CreateInStream(InStream);
        SalesInvoiceHeader."QR Code".CreateOutStream(BlobOutStr);

        CopyStream(BlobOutStr, InStream);
        // IF JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode') <> '' THEN BEGIN
        //     QRCodeFileName := GetQRCode(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'));
        //     QRCodeFileName := MoveToMagicPath(QRCodeFileName);
        //     //CLEAR(TempBlob);
        //     TempBlob.CreateOutStream(OutStream);
        //     FileManagement.BLOBImport(TempBlob, QRCodeFileName);
        //     SalesInvoiceHeader."QR Code".CreateOutStream(OutStream);
        // END;
        SalesInvoiceHeader.MODIFY(true);
        Message('Successfully Created IRN');
        // Erase the temporary file.

        //himanshu 221225

        // IF NOT ISSERVICETIER THEN
        //     IF EXISTS(QRCodeFileName) THEN
        //         ERASE(QRCodeFileName);

    end;

    procedure CreateEInvoiceToken() TokenId: Text
    var
        lCustCreated: Boolean;
        lStrPos: Integer;
        lFirstName: Text[50];
        lLastName: Text[50];
        JsonObj: JsonObject;
    begin
        EWaySetup.GET;
        //  ewaybill.GET;
        JsonObj.Add('email', EWaySetup.Username);
        JsonObj.Add('password', EWaySetup.Password);
        JsonObj.WriteTo(RequestText);
        MESSAGE('%1', RequestText);
        // JSonMgt.Initialize();
        // JSonMgt.StartJSon();
        // JSonMgt.AddToJSon('email', EWaySetup.Username);
        // JSonMgt.AddToJSon('password', EWaySetup.Password);
        // JSonMgt.EndJSon();
        // RequestText := JSonMgt.GetJSon();
        //MESSAGE('%1', RequestText);
        JSonMgt.UploadJSon2(EWaySetup."Token Login", RequestText, 'POST');
        MESSAGE('Response%1', RequestText);
        EWaySetup."Auth Token" := JSonMgt.ReadFirstJSonValue(RequestText, 'token');
        // EWaySetup."E-Password1" := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 1, 200);
        // EWaySetup."E-Password2" := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 201, 250);
        EWaySetup.MODIFY();
        // ewaybill.Password1 := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 1, 200);
        // ewaybill.Password2 := COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'token'), 201, 250);
        // ewaybill.MODIFY;
        // MESSAGE('Token Sucessfully Generated!!');
        // EXIT(DELCHR(TokenId, '=', '"'));
    end;

    procedure CheckState(DocNo: Code[50]): Boolean
    var
        GSTLedgerEntry: Record "GST Ledger Entry";
    begin
        GSTLedgerEntry.RESET();
        GSTLedgerEntry.SETRANGE("Document No.", DocNo);
        GSTLedgerEntry.SETFILTER("GST Component Code", '%1', 'SGST');
        IF GSTLedgerEntry.FINDFIRST() THEN
            EXIT(TRUE)
        ELSE
            EXIT(FALSE);
    end;

    local procedure "---GetQRCode---"()
    begin
    end;

    procedure GenrateQRCode(SalesInvoiceHeader: Record 112)
    var
        TempBlob: Codeunit "Temp Blob";
        FieldRef: FieldRef;
        QRCodeInput: Text;
        QRCodeFileName: Text;
        InStr: InStream;
    begin
        //QRCodnput := QRCodeTxt;
        //QRCodeFileName := GetQRCode(SalesInvoiceHeader."QR Code");
        TemBlob.CreateOutStream(OutStream);
        QRCodeFileName := MoveToMagicPath(QRCodeFileName); // To avoid confirmation dialogue on RTC.
        CLEAR(TempBlob);
        TemBlob.CreateInStream(InStr);
        FileManagement.BLOBImport(TempBlob, QRCodeFileName);
        SalesInvoiceHeader.MODIFY;

        //Himanshu 221225

        // IF NOT ISSERVICETIER THEN
        //     IF EXISTS(QRCodeFileName) THEN
        //         ERASE(QRCodeFileName);
    end;

    procedure MoveToMagicPath(SourceFileName: Text) DestinationFileName: Text[1024]
    var
        FileSystemObject: Text;
        Instr: InStream;
        OutStr: OutStream;
    begin
        TemBlob.CreateOutStream(OutStr);
        Temblob.CreateInStream(Instr);
        UploadIntoStream('Select file', '', '', FileSystemObject, Instr);

        CopyStream(OutStr, InStr);

        // User Temp Path
        // DestinationFileName := COPYSTR(FileManagement.ClientTempFileName(''), 1, 1024);
        // IF ISCLEAR(FileSystemObject) THEN
        //     CREATE(FileSystemObject, TRUE, TRUE);
        // FileSystemObject.MoveFile(SourceFileName, DestinationFileName);
    end;

    local procedure GetQRCode(QRCodeInput: Text) QRCodeFileName: Text
    var

        Client: HttpClient;
        Response: HttpResponseMessage;
        InStr: InStream;
        OutStr: OutStream;
        Url: text;

    begin
        //if Client.Get(url, Response) then
        Response.Content.ReadAs(InStr);
        TemBlob.CreateOutStream(OutStr);
        CopyStream(OutStr, InStr);

        // GetBarCodeProvider(IBarCodeProvider);
        // QRCodeFileName := IBarCodeProvider.GetBarcode(QRCodeInput);
    end;
    // procedure GetBarCodeProvider(IBarCodeProvider: DotNet QRCodeProvider)
    // var
    //     [RunOnClient]
    //     QRCodeProvider: DotNet QRCodeProvider;
    // begin
    //     CLEAR(QRCodeProvider);
    //     QRCodeProvider := QRCodeProvider.QRCodeProvider;
    //     IBarCodeProvider := QRCodeProvider;
    // end;
    procedure CanceleImvoice(SalesInvoiceHeader: Record 112)
    var
        lCustCreated: Boolean;
        lStrPos: Integer;
        lFirstName: Text[50];
        lLastName: Text[50];
        intYear: Integer;
        intMonth: Integer;
        intDay: Integer;
        DateValue: Date;
        DateText: Text;
    begin
        EWaySetup.GET;
        IF RecLocation.GET(SalesInvoiceHeader."Location Code") THEN BEGIN
            SupplierGSTINNo := RecLocation."GST Registration No.";
        END;
        JSonMgt.StartJSon;
        JSonMgt.AddToJSon('irn', SalesInvoiceHeader."IRN Hash");
        JSonMgt.AddToJSon('cnlRsn', '1');
        JSonMgt.AddToJSon('cnlRem', 'Wrong entry');
        JSonMgt.AddToJSon('userGstin', RecLocation."GST Registration No.");
        JSonMgt.EndJSon;
        RequestText := JSonMgt.GetJSon;
        MESSAGE('%1', RequestText);
        JSonMgt.UploadJSon('https://api.irisgst.com/irisgst/onyx/irn/cancel', RequestText, 'PUT');
        MESSAGE('%1', RequestText);
        // SalesInvoiceHeader."Canceled By" := USERID;  //Himanshu 231225
        // SalesInvoiceHeader.Canceled := TRUE;   //Himanshu 231225
        IF JSonMgt.ReadFirstJSonValue(RequestText, 'cancelDate') <> '' THEN BEGIN
            EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'cancelDate'), 1, 4));
            EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'cancelDate'), 6, 2));
            EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'cancelDate'), 9, 2));
            DateValue := DMY2DATE(intDay, intMonth, intYear);
            DateText := FORMAT(DateValue) + ' ' + FORMAT(TIME);
            EVALUATE(SalesInvoiceHeader."E-Inv. Cancelled Date", DateText);
            SalesInvoiceHeader.MODIFY(true);
            MESSAGE('Sucessfully Done');
        END;
    end;

    local procedure GetTotalGSTBaseAmt(DocumentNo: Code[20]; ItemNo: Code[20]) TotalAmt: Decimal
    var
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
    begin
        DetailedGSTLedgerEntry.SETRANGE("Document No.", DocumentNo);
        DetailedGSTLedgerEntry.SETRANGE("No.", ItemNo);
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                TotalAmt += DetailedGSTLedgerEntry."GST Base Amount";
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;

        EXIT(ABS(TotalAmt));
    end;

    //E-Invoice For Credit Memo
    procedure GetCreditMemoEInvoice(SalesCrMemoHeader: Record 114)
    var
        SGSTvalue1: Decimal;
        TotInvVal: Decimal;
        TotLineAmt: Decimal;
        CGSTvalue1: Decimal;
        IGSTvalue1: Decimal;
        State2: Record State;
        DescText: Text;
        SIL2: Record 113;
        TempBlob: Codeunit "Temp Blob";
        FieldRef: FieldRef;
        QRCodeInput: Text;
        QRCodeFileName: Text;
        intYear: Integer;
        intMonth: Integer;
        intDay: Integer;
        DateValue: Date;
        SalesCrMemoLine: Record 115;
        SalesCrMemoLine2: Record 115;
        SCMLine2: Record 115;
        SalesCrMemoLine3: Record 115;
        QRGenerator: Codeunit "QR Generator";
        BlobOutStr: OutStream;
    begin
        CreateEInvoiceToken();
        EWaySetup.GET;
        ComInfo.GET;
        IF RecLocation.GET(SalesCrMemoHeader."Location Code") THEN BEGIN
            SupplierGSTINNo := RecLocation."GST Registration No.";
            SupplierName := RecLocation.Name;
            SupplierAdd1 := RecLocation.Address;
            SupplierAdd2 := RecLocation."Address 2";
            SupplierCity := RecLocation.City;
            SupplierPinCode := COPYSTR(RecLocation."Post Code", 1, 6);
            RecState.GET(RecLocation."State Code");
            SupplierStateDesc := RecState."State Code (GST Reg. No.)"; //
            SupplierPhNo := COPYSTR(RecLocation."Phone No.", 1, 10);
            SupplierEmail := COPYSTR(RecLocation."E-Mail", 1, 50);
        END;

        WITH SalesCrMemoHeader DO BEGIN
            IF RecCust.GET("Sell-to Customer No.") THEN;
            CustGstin := RecCust."GST Registration No.";
            TrdName := "Bill-to Name";
            BillAdd1 := "Bill-to Address";
            BillAdd2 := "Bill-to Address 2";
            BillCity := "Bill-to City";
            BillPostCode := COPYSTR("Bill-to Post Code", 1, 6);
            // Dps
            SalesCrMemoLine.SETRANGE("Document No.", "No.");
            SalesCrMemoLine.SETRANGE(Type, SalesCrMemoLine.Type::Item);
            IF SalesCrMemoLine.FINDFIRST THEN
                IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Bill-to Address" THEN BEGIN
                    IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                        TESTFIELD("GST Bill-to State Code");
                        State1.GET("GST Bill-to State Code");
                        StateCode := State1."State Code (GST Reg. No.)";
                    END ELSE
                        StateCode := '';
                    IF Contact.GET("Bill-to Contact No.") THEN BEGIN
                        Ph := COPYSTR(Contact."Phone No.", 1, 10);
                        Em := COPYSTR(Contact."E-Mail", 1, 50);
                    END ELSE BEGIN
                        Ph := '';
                        Em := '';
                    END;
                END ELSE
                    IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Ship-to Address" THEN BEGIN
                        IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                            ShipState.GET("GST Ship-to State Code");
                            StateCode := ShipState."State Code (GST Reg. No.)";
                        END ELSE
                            StateCode := '';
                        IF ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code") THEN BEGIN
                            Ph := COPYSTR(ShipToAddr."Phone No.", 1, 10);
                            Em := COPYSTR(ShipToAddr."E-Mail", 1, 50);
                        END ELSE BEGIN
                            Ph := '';
                            Em := '';
                        END;
                    END ELSE BEGIN
                        StateCode := '';
                        Ph := '';
                        Em := '';
                    END;
        END;
        //
        IF (SalesCrMemoHeader."Ship-to Code" <> '') THEN BEGIN
            WITH SalesCrMemoHeader DO BEGIN
                ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
                IF ShipToAddr."GST Registration No." <> '' THEN
                    Gstin := ShipToAddr."GST Registration No."
                ELSE BEGIN
                    IF Cust.GET("Sell-to Customer No.") THEN;
                    Gstin := Cust."GST Registration No.";
                END;
                ShipTrdNm := "Ship-to Name";
                ShipBno := "Ship-to Address";
                ShipBnm := "Ship-to Address 2";
                ShipDst := "Ship-to City";
                ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
                StateBuff.GET("GST Ship-to State Code");
                ShipStcd := StateBuff."State Code (GST Reg. No.)";
                ShipPh := COPYSTR(ShipToAddr."Phone No.", 1, 10);
                ShipEmail := COPYSTR(ShipToAddr."E-Mail", 1, 50);
            END;
        END ELSE BEGIN
            WITH SalesCrMemoHeader DO BEGIN
                IF Cust.GET("Sell-to Customer No.") THEN;
                Gstin := Cust."GST Registration No.";
                ShipTrdNm := "Ship-to Name";
                ShipBno := "Ship-to Address";
                ShipBnm := "Ship-to Address 2";
                ShipDst := "Ship-to City";
                ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
                IF StateBuff.GET(Cust."State Code") THEN
                    ShipStcd := StateBuff."State Code (GST Reg. No.)";
                ShipPh := COPYSTR(Cust."Phone No.", 1, 10);
                ShipEmail := COPYSTR(Cust."E-Mail", 1, 50);
            END;
        END;


        GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                CGSTvalue1 += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            CGSTvalue1 := 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                SGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            SGSTvalue1 := 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                IGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            IGSTvalue1 := 0;

        StateCessValue := 0;
        GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN
            REPEAT
                StateCessValue += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;

        DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST %" > 0 THEN
                    cessValue += ABS(DetailedGSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;

        GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
                    StCesVal += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END;

        TotGSTAmt := 0;
        Disc := 0;
        OtherCrg := 0;

        SalesCrMemoHeader.CALCFIELDS(SalesCrMemoHeader.Amount);
        SalesCrMemoLine.RESET;
        SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        IF SalesCrMemoLine.FINDSET THEN BEGIN
            REPEAT

                TotLineAmt += SalesCrMemoLine."Line Amount";
                Disc1 += SalesCrMemoLine."Inv. Discount Amount";
                OtherCrg += SalesCrMemoLine."Pmt. Discount Amount";
            UNTIL SalesCrMemoLine.NEXT = 0;
        END;
        TotGSTAmt += CGSTvalue1 + SGSTvalue1 + IGSTvalue1 + StateCessValue + cessValue;
        AssVal := 0;
        AssVal2 := 0;

        SalesCrMemoLine.RESET;
        SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        //SalesCrMemoLine.SETFILTER("Total GST Amount", '<>%1', 0);
        IF SalesCrMemoLine.FINDSET THEN BEGIN
            REPEAT
                AssVal += SalesCrMemoLine.Amount;
            UNTIL SalesCrMemoLine.NEXT = 0;
        END;

        SalesCrMemoLine.RESET;
        SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        IF SalesCrMemoLine.FINDSET THEN BEGIN
            REPEAT
                TotLineAmt += SalesCrMemoLine."Line Amount";
                AssVal2 += SalesCrMemoLine."Line Amount" - SalesCrMemoLine."Inv. Discount Amount"; //+ SalesCrMemoLine."Charges To Customer";
            //     AssVal2 += SalesCrMemoLine."Line Amount"-SalesCrMemoLine."Line Discount Amount"+SalesCrMemoLine."Charges To Customer";
            UNTIL SalesCrMemoLine.NEXT = 0;
        END;
        AssVal := ROUND(
             CurrExchRate.ExchangeAmtFCYToLCY(
               WORKDATE, SalesCrMemoHeader."Currency Code", AssVal, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
        TotGSTAmt := ROUND(
            CurrExchRate.ExchangeAmtFCYToLCY(
              WORKDATE, SalesCrMemoHeader."Currency Code", TotGSTAmt, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
        Disc := ROUND(
            CurrExchRate.ExchangeAmtFCYToLCY(
              WORKDATE, SalesCrMemoHeader."Currency Code", Disc, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

        fREIGHT := 0;
        SalesCrMemoLine.RESET;
        SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        SalesCrMemoLine.SETRANGE(Type, SalesCrMemoLine.Type::"G/L Account");
        SalesCrMemoLine.SETFILTER("No.", '%1|%2', '56-45-2700', '56-45-2701');
        IF SalesCrMemoLine.FINDFIRST THEN
            fREIGHT := SalesCrMemoLine.Amount;


        JSonMgt.Initialize();
        JSonMgt.AddToJSon('userGstin', SupplierGSTINNo);
        JSonMgt.AddToJSonRaw('pobCode', 'null');
        JSonMgt.AddToJSon('supplyType', 'O');
        IF CheckState(SalesCrMemoHeader."No.") THEN
            JSonMgt.AddToJSon('ntr', 'Intra')
        ELSE
            JSonMgt.AddToJSon('ntr', 'Inter');
        IF SalesCrMemoHeader."Invoice Type" = SalesCrMemoHeader."Invoice Type"::"Debit Note" THEN
            JSonMgt.AddToJSon('docType', 'C')
        ELSE
            JSonMgt.AddToJSon('docType', 'C');
        IF SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Unregistered THEN
            JSonMgt.AddToJSon('catg', 'B2CS')
        ELSE
            JSonMgt.AddToJSon('catg', 'B2B');
        JSonMgt.AddToJSon('dst', 'O');
        IF SalesCrMemoHeader."Ship-to Code" <> '' THEN
            JSonMgt.AddToJSon('trnTyp', 'Bill To - Ship To')
        ELSE
            JSonMgt.AddToJSon('trnTyp', 'REG');
        JSonMgt.AddToJSon('no', SalesCrMemoHeader."No.");
        JSonMgt.AddToJSon('dt', FORMAT(SalesCrMemoHeader."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'));
        JSonMgt.AddToJSonRaw('refinum', 'null');
        JSonMgt.AddToJSonRaw('refidt', 'null');
        IF Cust.GET(SalesCrMemoHeader."Sell-to Customer No.") THEN;
        IF State2.GET(Cust."State Code") THEN;
        JSonMgt.AddToJSon('pos', State2."State Code (GST Reg. No.)"); //'07'
        JSonMgt.AddToJSonRaw('diffprcnt', 'null');
        JSonMgt.AddToJSonRaw('etin', 'null');
        JSonMgt.AddToJSon('rchrg', 'N');
        JSonMgt.AddToJSon('sgstin', SupplierGSTINNo);
        JSonMgt.AddToJSon('strdNm', SupplierName);
        JSonMgt.AddToJSon('slglNm', SupplierName);
        JSonMgt.AddToJSon('sbnm', SupplierAdd1);
        IF SupplierAdd2 <> '' THEN
            JSonMgt.AddToJSon('sflno', SupplierAdd2)
        ELSE
            JSonMgt.AddToJSon('sflno', 'SupplierAdd2');

        JSonMgt.AddToJSon('sloc', SupplierCity);
        JSonMgt.AddToJSon('sdst', '');
        JSonMgt.AddToJSon('sstcd', SupplierStateDesc);//);
        JSonMgt.AddToJSon('spin', SupplierPinCode);
        JSonMgt.AddToJSon('sph', SupplierPhNo);
        JSonMgt.AddToJSonRaw('sem', 'null');
        IF SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Unregistered THEN
            JSonMgt.AddToJSon('bgstin', 'URP')
        ELSE
            JSonMgt.AddToJSon('bgstin', CustGstin);
        JSonMgt.AddToJSon('btrdNm', TrdName);
        JSonMgt.AddToJSon('blglNm', TrdName);
        JSonMgt.AddToJSon('bbnm', BillAdd1);
        IF BillAdd2 <> '' THEN
            JSonMgt.AddToJSon('bflno', BillAdd2)
        ELSE
            JSonMgt.AddToJSon('bflno', 'null');
        JSonMgt.AddToJSon('bloc', SupplierCity);//BillCity
        JSonMgt.AddToJSon('bdst', '');
        IF State2.GET(Cust."State Code") THEN;
        //IF StateCode <> '' THEN
        //JSonMgt.AddToJSon('bstcd','09')
        //ELSE
        JSonMgt.AddToJSon('bstcd', State2."State Code (GST Reg. No.)");
        JSonMgt.AddToJSon('bpin', BillPostCode);
        IF Ph <> '' THEN
            JSonMgt.AddToJSon('bph', Ph)
        ELSE
            JSonMgt.AddToJSonRaw('bph', 'null');
        IF Em <> '' THEN
            JSonMgt.AddToJSon('bem', Em)
        ELSE
            JSonMgt.AddToJSonRaw('bem', 'null');
        JSonMgt.AddToJSonRaw('dgstin', 'null');
        JSonMgt.AddToJSonRaw('dtrdNm', 'null');
        JSonMgt.AddToJSonRaw('dlglNm', 'null');
        JSonMgt.AddToJSonRaw('dbnm', 'null');
        JSonMgt.AddToJSonRaw('dflno', 'null');
        JSonMgt.AddToJSonRaw('dloc', 'null');
        JSonMgt.AddToJSonRaw('ddst', 'null');
        JSonMgt.AddToJSonRaw('dstcd', 'null');
        JSonMgt.AddToJSonRaw('dpin', 'null');
        JSonMgt.AddToJSonRaw('dph', 'null');
        JSonMgt.AddToJSonRaw('dem', 'null');
        // 08-01-2024
        IF SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Registered THEN BEGIN
            IF SalesCrMemoHeader."Ship-to Code" = '' THEN BEGIN
                JSonMgt.AddToJSonRaw('togstin', 'null');
                JSonMgt.AddToJSonRaw('totrdNm', 'null');
                JSonMgt.AddToJSonRaw('tolglNm', 'null');
                JSonMgt.AddToJSonRaw('tobnm', 'null');
                JSonMgt.AddToJSonRaw('toflno', 'null');
                JSonMgt.AddToJSonRaw('toloc', 'null');
                JSonMgt.AddToJSonRaw('todst', 'null');
                JSonMgt.AddToJSonRaw('tostcd', 'null');
                JSonMgt.AddToJSonRaw('topin', 'null');
                IF ShipPh <> '' THEN
                    JSonMgt.AddToJSonRaw('toph', 'null')
                ELSE
                    JSonMgt.AddToJSonRaw('toph', 'null');
                IF ShipEmail <> '' THEN
                    JSonMgt.AddToJSonRaw('toem', 'null')
                ELSE
                    JSonMgt.AddToJSonRaw('toem', 'null');
            END ELSE BEGIN
                IF Cust.GET(SalesCrMemoHeader."Sell-to Customer No.") THEN;
                IF SalesCrMemoHeader."Ship-to Code" = '' THEN
                    JSonMgt.AddToJSon('togstin', 'null')
                ELSE
                    JSonMgt.AddToJSon('togstin', Cust."GST Registration No.");
                JSonMgt.AddToJSon('totrdNm', ShipTrdNm);
                JSonMgt.AddToJSon('tolglNm', ShipTrdNm);
                JSonMgt.AddToJSon('tobnm', ShipBno);
                IF ShipBnm <> '' THEN
                    JSonMgt.AddToJSon('toflno', ShipBnm)
                ELSE
                    JSonMgt.AddToJSon('toflno', 'null');
                JSonMgt.AddToJSon('toloc', ShipDst);
                JSonMgt.AddToJSon('todst', ShipDst);
                JSonMgt.AddToJSon('tostcd', ShipStcd);
                JSonMgt.AddToJSon('topin', ShipPin);
                IF ShipPh <> '' THEN
                    JSonMgt.AddToJSon('toph', ShipPh)
                ELSE
                    JSonMgt.AddToJSonRaw('toph', 'null');
                IF ShipEmail <> '' THEN
                    JSonMgt.AddToJSon('toem', ShipEmail)
                ELSE
                    JSonMgt.AddToJSonRaw('toem', 'null');
            END;
            JSonMgt.AddToJSonRaw('sbnum', 'null');
            JSonMgt.AddToJSonRaw('sbdt', 'null');
            JSonMgt.AddToJSonRaw('port', 'null');
            JSonMgt.AddToJSonRaw('expduty', 0);
            JSonMgt.AddToJSonRaw('cntcd', 'null');
            JSonMgt.AddToJSonRaw('forCur', 'null');
            JSonMgt.AddToJSonRaw('invForCur', 'null');
            JSonMgt.AddToJSon('taxSch', 'GST');
            // 08-01-2024

        END ELSE BEGIN
            JSonMgt.AddToJSonRaw('togstin', 'null');
            JSonMgt.AddToJSonRaw('totrdNm', 'null');
            JSonMgt.AddToJSonRaw('tolglNm', 'null');
            JSonMgt.AddToJSonRaw('tobnm', 'null');
            JSonMgt.AddToJSonRaw('toflno', 'null');
            JSonMgt.AddToJSonRaw('toloc', 'null');
            JSonMgt.AddToJSonRaw('todst', 'null');
            JSonMgt.AddToJSonRaw('tostcd', 'null');
            JSonMgt.AddToJSonRaw('topin', 'null');
            JSonMgt.AddToJSonRaw('toph', 'null');
            JSonMgt.AddToJSonRaw('toem', 'null');
            JSonMgt.AddToJSonRaw('sbnum', 'null');
            JSonMgt.AddToJSonRaw('sbdt', 'null');
            JSonMgt.AddToJSonRaw('port', 'null');
            JSonMgt.AddToJSonRaw('expduty', 0);
            JSonMgt.AddToJSonRaw('cntcd', 'null');
            JSonMgt.AddToJSonRaw('forCur', 'null');
            JSonMgt.AddToJSonRaw('invForCur', 'null');
            JSonMgt.AddToJSon('taxSch', 'GST');

        END;
        TotInvVal := TotLineAmt + TotGSTAmt + OtherCrg - Disc;
        // 08-01-2024
        JSonMgt.AddToJSonRaw('totinvval', TotInvVal);
        JSonMgt.AddToJSonRaw('totdisc', 0);
        JSonMgt.AddToJSonRaw('totfrt', 'null');
        JSonMgt.AddToJSonRaw('totins', 'null');
        JSonMgt.AddToJSonRaw('totpkg', 'null');
        JSonMgt.AddToJSonRaw('totothchrg', 0);
        //JSonMgt.AddToJSonRaw('totothchrg', CalcTCSAmt(SalesCrMemoHeader."No."));
        // 08-01-2004
        //  JSonMgt.AddToJSonRaw('tottxval',AssVal);
        // 08-01-2024
        // DPS

        IF AssVal <> 0 THEN
            JSonMgt.AddToJSonRaw('tottxval', AssVal)
        ELSE
            JSonMgt.AddToJSonRaw('tottxval', AssVal2);

        //
        JSonMgt.AddToJSonRaw('totiamt', IGSTvalue1);
        JSonMgt.AddToJSonRaw('totcamt', CGSTvalue1);
        JSonMgt.AddToJSonRaw('totsamt', SGSTvalue1);
        JSonMgt.AddToJSonRaw('totcsamt', cessValue);
        JSonMgt.AddToJSonRaw('totstcsamt', StateCessValue);
        JSonMgt.AddToJSonRaw('rndOffAmt', '0');
        JSonMgt.AddToJSon('sec7act', 'N');
        JSonMgt.AddToJSonRaw('invStDt', 'null');
        JSonMgt.AddToJSonRaw('invEndDt', 'null');
        JSonMgt.AddToJSonRaw('invRmk', 'null');
        JSonMgt.AddToJSonRaw('omon', 'null');
        JSonMgt.AddToJSonRaw('odty', 'null');
        JSonMgt.AddToJSonRaw('oinvtyp', 'null');
        JSonMgt.AddToJSonRaw('octin', 'null');
        JSonMgt.AddToJSonRaw('userIRN', 'null');
        JSonMgt.AddToJSonRaw('payNm', 'null');
        JSonMgt.AddToJSonRaw('acctdet', 'null');
        JSonMgt.AddToJSonRaw('mode', 'null');
        JSonMgt.AddToJSonRaw('ifsc', 'null');
        JSonMgt.AddToJSonRaw('payTerm', 'null');
        JSonMgt.AddToJSonRaw('payInstr', 'null');
        JSonMgt.AddToJSonRaw('crTrn', 'null');
        JSonMgt.AddToJSonRaw('dirDr', 'null');
        JSonMgt.AddToJSonRaw('crDay', 'null');
        JSonMgt.AddToJSonRaw('balAmt', 'null');
        JSonMgt.AddToJSonRaw('paidAmt', 'null');
        JSonMgt.AddToJSonRaw('payDueDt', 'null');
        JSonMgt.AddToJSonRaw('transId', 'null');
        JSonMgt.AddToJSon('subSplyTyp', 'Supply');
        JSonMgt.AddToJSonRaw('subSplyDes', 'null');
        JSonMgt.AddToJSonRaw('kdrefinum', 'null');
        JSonMgt.AddToJSonRaw('kdrefidt', 'null');
        JSonMgt.AddToJSonRaw('transMode', 'null');
        JSonMgt.AddToJSonRaw('vehTyp', 'null');
        JSonMgt.AddToJSonRaw('transDist', 'null');
        JSonMgt.AddToJSonRaw('transName', 'null');
        JSonMgt.AddToJSonRaw('transDocNo', 'null');
        JSonMgt.AddToJSonRaw('transdocdate', 'null');
        JSonMgt.AddToJSonRaw('vehNo', 'null');
        JSonMgt.AddToJSonRaw('clmrfnd', 'null');
        JSonMgt.AddToJSonRaw('rfndelg', 'null');
        JSonMgt.AddToJSonRaw('boef', 'null');
        JSonMgt.AddToJSonRaw('fy', 'null');
        JSonMgt.AddToJSonRaw('refnum', 'null');
        JSonMgt.AddToJSonRaw('pdt', 'null');
        JSonMgt.AddToJSonRaw('ivst', 'null');
        JSonMgt.AddToJSonRaw('cptycde', 'null');
        JSonMgt.AddToJSon('gen1', 'abcd');
        JSonMgt.AddToJSon('gen2', 'abcd');
        JSonMgt.AddToJSon('gen3', 'abcd');
        JSonMgt.AddToJSon('gen4', 'abcd');
        JSonMgt.AddToJSon('gen5', 'abcd');
        JSonMgt.AddToJSon('gen6', 'abcd');
        JSonMgt.AddToJSon('gen7', 'abcd');
        JSonMgt.AddToJSon('gen8', 'abcd');
        JSonMgt.AddToJSon('gen9', 'abcd');
        JSonMgt.AddToJSon('gen10', 'abcd');
        JSonMgt.AddToJSon('gen11', 'abcd');
        JSonMgt.AddToJSon('gen12', 'abcd');
        JSonMgt.AddToJSon('gen13', 'abcd');
        JSonMgt.AddToJSon('gen14', 'abcd');
        JSonMgt.AddToJSon('gen15', 'abcd');
        JSonMgt.AddToJSon('gen16', 'abcd');
        JSonMgt.AddToJSon('gen17', 'abcd');
        JSonMgt.AddToJSon('gen18', 'abcd');
        JSonMgt.AddToJSon('gen19', 'abcd');
        JSonMgt.AddToJSon('gen20', 'abcd');
        JSonMgt.AddToJSon('gen21', 'abcd');
        JSonMgt.AddToJSon('gen22', 'abcd');
        JSonMgt.AddToJSon('gen23', 'abcd');
        JSonMgt.AddToJSon('gen24', 'abcd');
        JSonMgt.AddToJSon('gen25', 'abcd');
        JSonMgt.AddToJSon('gen26', 'abcd');
        JSonMgt.AddToJSon('gen27', 'abcd');
        JSonMgt.AddToJSon('gen28', 'abcd');
        JSonMgt.AddToJSon('gen29', 'abcd');
        JSonMgt.AddToJSon('gen30', 'abcd');
        JSonMgt.AddToJSon('pobewb', 'null');
        JSonMgt.AddToJSon('Pobret', 'null');
        JSonMgt.AddToJSon('tcsrt', 'null');
        JSonMgt.AddToJSon('tcsamt', '0');
        JSonMgt.AddToJSon('pretcs', '0');
        JSonMgt.AddToJSon('genIrn', 'true');
        JSonMgt.AddToJSon('genewb', 'N');
        JSonMgt.AddToJSon('signedDataReq', 'true');

        Sr := 0;
        SalesCrMemoLine3.RESET;
        SalesCrMemoLine3.SETRANGE("Document No.", SalesCrMemoHeader."No.");
        SalesCrMemoLine3.SETFILTER(Quantity, '<>%1', 0);
        SalesCrMemoLine3.SETFILTER("No.", '<>%1', '41-22-1200');
        IF SalesCrMemoLine3.FINDFIRST THEN BEGIN
            JSonMgt.StartJsonArray2('itemList');
            REPEAT
                // MESSAGE('%1',SalesCrMemoLine3."Line No.");
                Sr += 1;
                SCMLine2.RESET;
                SCMLine2.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
                SCMLine2.SETRANGE(SCMLine2.Type, SCMLine2.Type::Item);
                IF SCMLine2.FINDFIRST THEN
                    DescText := SCMLine2.Description;

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    CGSTRate := DetailedGSTLedgerEntry."GST %";
                    CGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END ELSE BEGIN
                    CGSTRate := 0;
                    CGSTLineAmt := 0;
                END;

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    SGSTRate := DetailedGSTLedgerEntry."GST %";
                    SGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END ELSE BEGIN
                    SGSTRate := 0;
                    SGSTLineAmt := 0;
                END;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
                //  DetailedGSTLedgerEntry.SETRANGE("No.",SalesCrMemoLine3."No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
                    IGSTRate := DetailedGSTLedgerEntry."GST %";
                    IGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
                END
                ELSE BEGIN
                    IGSTRate := 0;
                    IGSTLineAmt := 0;
                END;

                CesRt := 0;
                CesNonAdval := 0;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN
                    IF DetailedGSTLedgerEntry."GST %" > 0 THEN
                        CesRt := DetailedGSTLedgerEntry."GST %"
                    ELSE
                        CesNonAdval := ABS(DetailedGSTLedgerEntry."GST Amount");

                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
                IF DetailedGSTLedgerEntry.FINDFIRST THEN
                    CesRt := DetailedGSTLedgerEntry."GST %";

                StateCes := 0;
                DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine."Line No.");
                DetailedGSTLedgerEntry.SETRANGE("GST Component Code");
                IF DetailedGSTLedgerEntry.FINDSET THEN
                    REPEAT
                        IF NOT (DetailedGSTLedgerEntry."GST Component Code" IN ['CGST', 'SGST', 'IGST', 'CESS', 'INTERCESS'])
                        THEN
                            IF GSTComponent.GET(DetailedGSTLedgerEntry."GST Component Code") THEN
                                StateCes := DetailedGSTLedgerEntry."GST %";
                    UNTIL DetailedGSTLedgerEntry.NEXT = 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        CGSTAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    CGSTAmt := 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        SGSTAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    SGSTAmt := 0;
                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        IGSTAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END ELSE
                    IGSTAmt := 0;

                CesAmt := 0;
                CesNonAdAmt := 0;
                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
                IF GSTLedgerEntry.FINDSET THEN
                    REPEAT
                        CesAmt += ABS(GSTLedgerEntry."GST Amount")
                    UNTIL GSTLedgerEntry.NEXT = 0;


                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                GSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
                IF GSTLedgerEntry.FINDFIRST THEN
                    REPEAT
                        CesAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;

                GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine."Document No.");
                GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
                IF GSTLedgerEntry.FINDSET THEN BEGIN
                    REPEAT
                        IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
                            StCesAmt += ABS(GSTLedgerEntry."GST Amount");
                    UNTIL GSTLedgerEntry.NEXT = 0;
                END;
                AssValAmt := 0;
                TotalGSTAmt := 0;
                Disc := 0;
                SalesCrMemoLine2.SETRANGE("Document No.", SalesCrMemoHeader."No.");
                IF SalesCrMemoLine2.FINDSET THEN BEGIN
                    REPEAT
                        AssValAmt += SalesCrMemoLine2.Amount;
                        TotalGSTAmt += CGSTAmt + SGSTAmt + IGSTAmt + CesAmt + StCesAmt;//SalesCrMemoLine2."Total GST Amount";
                        //
                        Disc += SalesCrMemoLine2."Inv. Discount Amount";
                    //   Disc += SalesCrMemoLine2."Line Discount Amount";
                    UNTIL SalesCrMemoLine2.NEXT = 0;
                END;
                // PFAmt := 0;
                // strucorddet.RESET;
                // strucorddet.SETRANGE(strucorddet."Invoice No.", SalesCrMemoHeader."No.");
                // strucorddet.SETFILTER(strucorddet."Tax/Charge Group", 'PACKING');
                // IF strucorddet.FINDFIRST THEN
                //     REPEAT
                //         PFAmt := PFAmt + strucorddet.Amount;
                //     UNTIL strucorddet.NEXT = 0;

                AssValAmt := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesCrMemoHeader."Currency Code", AssVal, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
                TotalGSTAmt := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesCrMemoHeader."Currency Code", TotGSTAmt, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

                Disc := ROUND(
                    CurrExchRate.ExchangeAmtFCYToLCY(
                      WORKDATE, SalesCrMemoHeader."Currency Code", Disc, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

                JSonMgt.StartJSon;
                JSonMgt.AddToJSonRaw('barcode', 'null');
                JSonMgt.AddToJSonRaw('bchExpDt', 'null');
                JSonMgt.AddToJSonRaw('bchWrDt', 'null');
                JSonMgt.AddToJSonRaw('bchnm', 'null');
                JSonMgt.AddToJSonRaw('camt', CGSTLineAmt);
                JSonMgt.AddToJSonRaw('cesNonAdval', '0');
                JSonMgt.AddToJSonRaw('stCesNonAdvl', '0');
                JSonMgt.AddToJSonRaw('crt', CGSTRate);
                JSonMgt.AddToJSonRaw('csamt', '0');
                JSonMgt.AddToJSonRaw('csrt', '0');
                //
                JSonMgt.AddToJSonRaw('disc', SalesCrMemoLine3."Inv. Discount Amount");
                //    JSonMgt.AddToJSonRaw('disc',SalesCrMemoLine."Line Discount Amount");
                JSonMgt.AddToJSonRaw('freeQty', '0');
                JSonMgt.AddToJSon('hsnCd', SalesCrMemoLine3."HSN/SAC Code");
                JSonMgt.AddToJSonRaw('iamt', IGSTLineAmt);
                JSonMgt.AddToJSonRaw('irt', IGSTRate);
                JSonMgt.AddToJSonRaw('isServc', 'null');
                JSonMgt.AddToJSonRaw('itmgen1', 'null');
                JSonMgt.AddToJSonRaw('itmgen2', 'null');
                JSonMgt.AddToJSonRaw('itmgen3', 'null');
                JSonMgt.AddToJSonRaw('itmgen4', 'null');
                JSonMgt.AddToJSonRaw('itmgen5', 'null');
                JSonMgt.AddToJSonRaw('itmgen6', 'null');
                JSonMgt.AddToJSonRaw('itmgen7', 'null');
                JSonMgt.AddToJSonRaw('itmgen8', 'null');
                JSonMgt.AddToJSonRaw('itmgen9', 'null');
                JSonMgt.AddToJSonRaw('itmgen10', 'null');
                /// TaxableAmount :=GetTotalGSTBaseAmt(SalesInvLine."Document No.",SalesInvLine."No.");
                DetailedGSTLedgerEntry2.RESET;
                DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesCrMemoLine3."Document No.");
                DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesCrMemoLine3."Line No.");
                DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesCrMemoLine3."No.");
                IF DetailedGSTLedgerEntry2.FINDSET THEN BEGIN
                    REPEAT
                        // GSTBaseAmt := ABS(
                        //     DetailedGSTLedgerEntry2."GST Base Amount");
                        CASE DetailedGSTLedgerEntry2."GST Component Code" OF
                            'CGST':
                                Cgst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");

                            'SGST':
                                Sgst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");

                            'IGST':
                                Igst1 += ABS(DetailedGSTLedgerEntry2."GST Amount");
                        END;
                    UNTIL DetailedGSTLedgerEntry2.NEXT = 0;
                    JSonMgt.AddToJSonRaw('itmVal', (ABS(DetailedGSTLedgerEntry2."GST Base Amount") + Cgst1 + Igst1 + Sgst1))
                end
                ELSE
                    JSonMgt.AddToJSonRaw('itmVal', Round(SalesCrMemoLine3."Line Amount" - SalesCrMemoLine3."Inv. Discount Amount", 0.01, '='));
                //JSonMgt.AddToJSonRaw('itmVal',SalesCrMemoLine."Line Amount"-SalesCrMemoLine."Line Discount Amount"+SalesCrMemoLine."Charges To Customer");
                //Sr+=1;
                JSonMgt.AddToJSon('num', Sr);
                JSonMgt.AddToJSonRaw('ordLineRef', 'null');
                JSonMgt.AddToJSonRaw('orgCntry', 'null');
                JSonMgt.AddToJSonRaw('othchrg', 'null');
                JSonMgt.AddToJSon('prdDesc', SalesCrMemoLine3.Description);
                JSonMgt.AddToJSon('prdSlNo', 'null');
                JSonMgt.AddToJSonRaw('preTaxVal', '0');
                JSonMgt.AddToJSonRaw('qty', SalesCrMemoLine3.Quantity);
                JSonMgt.AddToJSonRaw('rt', '0');
                JSonMgt.AddToJSonRaw('samt', SGSTLineAmt);
                JSonMgt.AddToJSonRaw('srt', SGSTRate);



                JSonMgt.AddToJSonRaw('stcsamt', '0');
                JSonMgt.AddToJSonRaw('stcsrt', '0');
                //IF SalesInvLine.Type=SalesInvLine.Type::Item THEN
                JSonMgt.AddToJSonRaw('sval', Round((SalesCrMemoLine3."Line Amount"), 0.01, '='));//(TaxableAmount)//+ SalesCrMemoLine3."Charges To Customer"

                JSonMgt.AddToJSonRaw('txp', 'null');
                DetailedGSTLedgerEntry2.RESET;
                DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesCrMemoLine3."Document No.");
                DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesCrMemoLine3."Line No.");
                DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesCrMemoLine3."No.");
                IF DetailedGSTLedgerEntry2.FINDFIRST THEN // BEGIN
                    JSonMgt.AddToJSonRaw('txval', ABS(DetailedGSTLedgerEntry2."GST Base Amount"))//TaxableAmount)
                                                                                                 // 08-01-2024
                ELSE
                    JSonMgt.AddToJSonRaw('txval', (SalesCrMemoLine3."Line Amount") - SalesCrMemoLine3."Inv. Discount Amount");//TaxableAmount)
                                                                                                                              // JSonMgt.AddToJSonRaw('txval',(SalesCrMemoLine."Line Amount"+ SalesCrMemoLine."Charges To Customer")-SalesCrMemoLine."Line Discount Amount");
                                                                                                                              //
                                                                                                                              // END;
                IF SalesCrMemoLine.Type = SalesCrMemoLine3.Type::Item THEN BEGIN
                    IF SalesCrMemoLine."Unit of Measure Code" = 'MT' THEN
                        JSonMgt.AddToJSon('unit', 'MTS')
                    ELSE
                        JSonMgt.AddToJSon('unit', SalesCrMemoLine."Unit of Measure Code");
                END ELSE BEGIN
                    JSonMgt.AddToJSon('unit', 'OTH');
                END;
                // Dps
                JSonMgt.AddToJSonRaw('unitPrice', ROUND((SalesCrMemoLine3."Line Amount" - SalesCrMemoLine3."Inv. Discount Amount") / SalesCrMemoLine3.Quantity, 0.01));
                //    JSonMgt.AddToJSonRaw('unitPrice',(SalesCrMemoLine."Line Amount"-SalesCrMemoLine."Inv. Discount Amount")/SalesCrMemoLine.Quantity);
                JSonMgt.EndJSon;
            UNTIL SalesCrMemoLine3.NEXT = 0;
        END;
        JSonMgt.EndJSonArray;


        JSonMgt.StartJsonArray2('invItmOtherDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSon('attNm', 'null');
        JSonMgt.AddToJSon('attVal', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invOthDocDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSon('url', 'null');
        JSonMgt.AddToJSon('docs', 'null');
        JSonMgt.AddToJSon('infoDtls', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invRefPreDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSonRaw('oinum', 'null');
        JSonMgt.AddToJSonRaw('oidt', 'null');
        JSonMgt.AddToJSonRaw('othRefNo', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;

        JSonMgt.StartJsonArray2('invRefContDtls');
        JSonMgt.StartJSon;
        JSonMgt.AddToJSonRaw('raref', 'null');
        JSonMgt.AddToJSonRaw('radt', 'null');
        JSonMgt.AddToJSonRaw('tendref', 'null');
        JSonMgt.AddToJSonRaw('contref', 'null');
        JSonMgt.AddToJSonRaw('extref', 'null');
        JSonMgt.AddToJSonRaw('projref', 'null');
        JSonMgt.AddToJSonRaw('poref', 'null');
        JSonMgt.AddToJSonRaw('porefdt', 'null');
        JSonMgt.EndJSon;
        JSonMgt.EndJSonArray;
        JSonMgt.EndJSon;
        RequestText := JSonMgt.GetJSon;
        MESSAGE('%1', RequestText);
        EWaySetup.GET();
        JSonMgt.UploadJSon2(EWaySetup."E- Invocie Url", RequestText, 'POST');
        MESSAGE('%1', RequestText);
        SalesCrMemoHeader."IRN Hash" := JSonMgt.ReadFirstJSonValue(RequestText, 'irn');
        SalesCrMemoHeader."Acknowledgement No." := JSonMgt.ReadFirstJSonValue(RequestText, 'ackNo');
        IF JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt') <> '' THEN BEGIN
            EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 1, 4));
            EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 6, 2));
            EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 9, 2));
            DateValue := DMY2DATE(intDay, intMonth, intYear);
            DateText := FORMAT(DateValue) + ' ' + FORMAT(TIME);
            EVALUATE(SalesCrMemoHeader."Acknowledgement Date", DateText);
        END;
        QRGenerator.GenerateQRCodeImage(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'), TempBlob);
        TempBlob.CreateOutStream(OutStream);
        SalesCrMemoHeader.CalcFields("QR Code");
        TempBlob.CreateInStream(InStream);
        SalesCrMemoHeader."QR Code".CreateOutStream(BlobOutStr);

        CopyStream(BlobOutStr, InStream);
        // IF JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode') <> '' THEN BEGIN
        //     QRCodeFileName := GetQRCode(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'));
        //     QRCodeFileName := MoveToMagicPath(QRCodeFileName); // To avoid confirmation dialogue on RTC.
        //     CLEAR(TempBlob);
        //     TempBlob.CALCFIELDS(Blob);
        //     FileManagement.BLOBImport(TempBlob, QRCodeFileName);
        //     SalesCrMemoHeader."QR Code" := TempBlob.Blob;
        // END;

        SalesCrMemoHeader.MODIFY(true);
        Message('Successfully Created IRN');


        // IF NOT ISSERVICETIER THEN
        //     IF EXISTS(QRCodeFileName) THEN
        //         ERASE(QRCodeFileName);

    end;


    procedure UpdateQRCodeForTest(TxtQRCode: Text; InvoiceNo: Code[20])
    var
        SalesInvoiceHeader: Record 112;
        TempBlob: Codeunit "Temp Blob";
    begin
        QRCodeFileName := GetQRCode(TxtQRCode);
        QRCodeFileName := MoveToMagicPath(QRCodeFileName); // To avoid confirmation dialogue on RTC.
        //MESSAGE('%1',QRCodeFileName);
        CLEAR(TempBlob);
        TemBlob.CreateInStream();
        // TempBlob.CALCFIELDS(Blob); //Himanshu 221225
        // Dps
        FileManagement.BLOBImport(TempBlob, QRCodeFileName);
        IF SalesInvoiceHeader.GET(InvoiceNo) THEN BEGIN
            SalesInvoiceHeader."QR Code".CreateOutStream(OutStream);
            SalesInvoiceHeader.MODIFY;
        END;
        //
    end;

    local procedure "---CreditMemo-----"()
    begin
    end;


    // procedure GetECreditMemo(SalesCrMemoHeader: Record 114)
    // var
    //     SGSTvalue1: Decimal;
    //     CGSTvalue1: Decimal;
    //     IGSTvalue1: Decimal;
    //     State2: Record State;
    //     DescText: Text;
    //     SIL2: Record 115;
    //     TempBlob: codeunit "Temp Blob";
    //     FieldRef: FieldRef;
    //     QRCodeInput: Text;
    //     QRCodeFileName: Text;
    //     intYear: Integer;
    //     intMonth: Integer;
    //     intDay: Integer;
    //     DateValue: Date;
    //     SalesCrMemoLine: Record 115;
    //     SalesCrMemoLine1: Record 115;
    //     SalesCrMemoLine3: Record 115;
    // begin

    //     EWaySetup.GET;
    //     ComInfo.GET;
    //     IF RecLocation.GET(SalesCrMemoHeader."Location Code") THEN BEGIN
    //         SupplierGSTINNo := RecLocation."GST Registration No.";
    //         SupplierName := RecLocation.Name;
    //         SupplierAdd1 := RecLocation.Address;
    //         SupplierAdd2 := RecLocation."Address 2";
    //         SupplierCity := RecLocation.City;
    //         SupplierPinCode := COPYSTR(RecLocation."Post Code", 1, 6);
    //         RecState.GET(RecLocation."State Code");
    //         SupplierStateDesc := RecState."State Code (GST Reg. No.)"; //
    //         SupplierPhNo := COPYSTR(RecLocation."Phone No.", 1, 10);
    //         SupplierEmail := COPYSTR(RecLocation."E-Mail", 1, 50);
    //     END;

    //     WITH SalesCrMemoHeader DO BEGIN
    //         IF RecCust.GET("Sell-to Customer No.") THEN;
    //         CustGstin := RecCust."GST Registration No.";
    //         TrdName := "Bill-to Name";
    //         BillAdd1 := "Bill-to Address";
    //         BillAdd2 := "Bill-to Address 2";
    //         BillCity := "Bill-to City";
    //         BillPostCode := COPYSTR("Bill-to Post Code", 1, 6);
    //         SalesCrMemoLine.SETRANGE("Document No.", "No.");
    //         SalesCrMemoLine.SETRANGE(Type, SalesInvLine.Type::Item);
    //         IF SalesCrMemoLine.FINDFIRST THEN
    //             IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Bill-to Address" THEN BEGIN
    //                 IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
    //                     TESTFIELD("GST Bill-to State Code");
    //                     State1.GET("GST Bill-to State Code");
    //                     StateCode := State1."State Code (GST Reg. No.)";
    //                 END ELSE
    //                     StateCode := '';
    //                 IF Contact.GET("Bill-to Contact No.") THEN BEGIN
    //                     Ph := COPYSTR(Contact."Phone No.", 1, 10);
    //                     Em := COPYSTR(Contact."E-Mail", 1, 50);
    //                 END ELSE BEGIN
    //                     Ph := '';
    //                     Em := '';
    //                 END;
    //             END ELSE
    //                 IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Ship-to Address" THEN BEGIN
    //                     IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
    //                         ShipState.GET("GST Ship-to State Code");
    //                         StateCode := ShipState."State Code (GST Reg. No.)";
    //                     END ELSE
    //                         StateCode := '';
    //                     IF ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code") THEN BEGIN
    //                         Ph := COPYSTR(ShipToAddr."Phone No.", 1, 10);
    //                         Em := COPYSTR(ShipToAddr."E-Mail", 1, 50);
    //                     END ELSE BEGIN
    //                         Ph := '';
    //                         Em := '';
    //                     END;
    //                 END ELSE BEGIN
    //                     StateCode := '';
    //                     Ph := '';
    //                     Em := '';
    //                 END;
    //     END;

    //     IF (SalesCrMemoHeader."Ship-to Code" <> '') THEN BEGIN
    //         WITH SalesCrMemoHeader DO BEGIN
    //             ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
    //             IF ShipToAddr."GST Registration No." <> '' THEN
    //                 Gstin := ShipToAddr."GST Registration No."
    //             ELSE BEGIN
    //                 IF Cust.GET("Sell-to Customer No.") THEN;
    //                 Gstin := Cust."GST Registration No.";
    //             END;
    //             ShipTrdNm := "Ship-to Name";
    //             ShipBno := "Ship-to Address";
    //             ShipBnm := "Ship-to Address 2";
    //             ShipDst := "Ship-to City";
    //             ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
    //             StateBuff.GET("GST Ship-to State Code");
    //             ShipStcd := StateBuff."State Code (GST Reg. No.)";
    //             ShipPh := COPYSTR(ShipToAddr."Phone No.", 1, 10);
    //             ShipEmail := COPYSTR(ShipToAddr."E-Mail", 1, 50);
    //         END;
    //     END ELSE BEGIN
    //         WITH SalesCrMemoHeader DO BEGIN
    //             IF Cust.GET("Sell-to Customer No.") THEN;
    //             Gstin := Cust."GST Registration No.";
    //             ShipTrdNm := "Ship-to Name";
    //             ShipBno := "Ship-to Address";
    //             ShipBnm := "Ship-to Address 2";
    //             ShipDst := "Ship-to City";
    //             ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
    //             IF StateBuff.GET(Cust."State Code") THEN
    //                 ShipStcd := StateBuff."State Code (GST Reg. No.)";
    //             ShipPh := COPYSTR(Cust."Phone No.", 1, 10);
    //             ShipEmail := COPYSTR(Cust."E-Mail", 1, 50);
    //         END;
    //     END;


    //     GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             CGSTvalue1 += ABS(GSTLedgerEntry."GST Amount");
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         CGSTvalue1 := 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             SGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         SGSTvalue1 := 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             IGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         IGSTvalue1 := 0;

    //     StateCessValue := 0;
    //     GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //     IF GSTLedgerEntry.FINDSET THEN
    //         REPEAT
    //             StateCessValue += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;

    //     DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //     IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //         REPEAT
    //             IF DetailedGSTLedgerEntry."GST %" > 0 THEN
    //                 cessValue += ABS(DetailedGSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
    //                 StCesVal += ABS(GSTLedgerEntry."GST Amount");
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END;

    //     TotGSTAmt := 0;
    //     Disc := 0;
    //     OtherCrg := 0;
    //     SalesCrMemoHeader.CALCFIELDS(SalesCrMemoHeader."Amount to Customer");
    //     SalesCrMemoLine.RESET;
    //     SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     IF SalesCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             TotGSTAmt += SalesCrMemoLine."Total GST Amount";
    //             Disc1 += SalesCrMemoLine."Inv. Discount Amount";
    //             //  Disc1 += SalesCrMemoLine."Line Discount Amount";
    //             OtherCrg += SalesCrMemoLine."Charges To Customer";
    //         UNTIL SalesCrMemoLine.NEXT = 0;
    //     END;

    //     AssVal := 0;
    //     AssVal2 := 0;
    //     SalesCrMemoLine.RESET;
    //     SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     SalesCrMemoLine.SETFILTER("Total GST Amount", '<>%1', 0);
    //     IF SalesCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             AssVal += SalesCrMemoLine."GST Base Amount";
    //         UNTIL SalesCrMemoLine.NEXT = 0;
    //     END;

    //     SalesCrMemoLine.RESET;
    //     SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     IF SalesCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             AssVal2 += SalesCrMemoLine."Line Amount" - SalesCrMemoLine."Inv. Discount Amount" + SalesCrMemoLine."Charges To Customer";
    //         //   AssVal2 += SalesCrMemoLine."Line Amount"-SalesCrMemoLine."Line Discount Amount"+SalesCrMemoLine."Charges To Customer";
    //         UNTIL SalesCrMemoLine.NEXT = 0;
    //     END;


    //     fREIGHT := 0;
    //     SalesCrMemoLine1.RESET;
    //     SalesCrMemoLine1.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //     SalesCrMemoLine1.SETRANGE(Type, SalesCrMemoLine1.Type::"G/L Account");
    //     SalesCrMemoLine1.SETFILTER("No.", '%1|%2', '56-45-2700', '56-45-2701');
    //     IF SalesCrMemoLine1.FINDFIRST THEN
    //         fREIGHT := SalesCrMemoLine1.Amount;


    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('userGstin', SupplierGSTINNo);
    //     JSonMgt.AddToJSonRaw('pobCode', 'null');
    //     JSonMgt.AddToJSon('supplyType', 'O');
    //     IF CheckState(SalesCrMemoHeader."No.") THEN
    //         JSonMgt.AddToJSon('ntr', 'Intra')
    //     ELSE
    //         JSonMgt.AddToJSon('ntr', 'Inter');
    //     IF SalesCrMemoHeader."Invoice Type" = SalesCrMemoHeader."Invoice Type"::"Debit Note" THEN
    //         JSonMgt.AddToJSon('docType', 'D')
    //     ELSE
    //         JSonMgt.AddToJSon('docType', 'C');
    //     IF SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Unregistered THEN
    //         JSonMgt.AddToJSon('catg', 'B2CS')
    //     ELSE
    //         IF (SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::"Deemed Export") OR (SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::"SEZ Unit") THEN
    //             JSonMgt.AddToJSon('catg', 'SEWOP')
    //         ELSE
    //             JSonMgt.AddToJSon('catg', 'B2B');
    //     JSonMgt.AddToJSon('dst', 'O');
    //     IF SalesCrMemoHeader."Ship-to Code" <> '' THEN
    //         JSonMgt.AddToJSon('trnTyp', 'Bill To - Ship To')
    //     ELSE
    //         JSonMgt.AddToJSon('trnTyp', 'REG');
    //     JSonMgt.AddToJSon('no', SalesCrMemoHeader."No.");
    //     JSonMgt.AddToJSon('dt', FORMAT(SalesCrMemoHeader."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'));
    //     JSonMgt.AddToJSonRaw('refinum', 'null');
    //     JSonMgt.AddToJSonRaw('refidt', 'null');
    //     IF Cust.GET(SalesCrMemoHeader."Sell-to Customer No.") THEN;
    //     IF State2.GET(Cust."State Code") THEN;
    //     JSonMgt.AddToJSon('pos', State2."State Code (GST Reg. No.)"); //'07'
    //     JSonMgt.AddToJSonRaw('diffprcnt', 'null');
    //     JSonMgt.AddToJSonRaw('etin', 'null');
    //     JSonMgt.AddToJSon('rchrg', 'N');
    //     JSonMgt.AddToJSon('sgstin', SupplierGSTINNo);
    //     JSonMgt.AddToJSon('strdNm', SupplierName);
    //     JSonMgt.AddToJSon('slglNm', SupplierName);
    //     JSonMgt.AddToJSon('sbnm', SupplierAdd1);
    //     IF SupplierAdd2 <> '' THEN
    //         JSonMgt.AddToJSon('sflno', SupplierAdd2)
    //     ELSE
    //         JSonMgt.AddToJSon('sflno', 'SupplierAdd2');

    //     JSonMgt.AddToJSon('sloc', SupplierCity);
    //     JSonMgt.AddToJSon('sdst', '');
    //     JSonMgt.AddToJSon('sstcd', SupplierStateDesc);//);
    //     JSonMgt.AddToJSon('spin', SupplierPinCode);
    //     JSonMgt.AddToJSon('sph', SupplierPhNo);
    //     JSonMgt.AddToJSon('sem', SupplierEmail);
    //     IF SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Unregistered THEN
    //         JSonMgt.AddToJSon('bgstin', 'URP')
    //     ELSE
    //         JSonMgt.AddToJSon('bgstin', CustGstin);
    //     JSonMgt.AddToJSon('btrdNm', TrdName);
    //     JSonMgt.AddToJSon('blglNm', TrdName);
    //     JSonMgt.AddToJSon('bbnm', BillAdd1);
    //     IF BillAdd2 <> '' THEN
    //         JSonMgt.AddToJSon('bflno', BillAdd2)
    //     ELSE
    //         JSonMgt.AddToJSon('bflno', 'null');
    //     JSonMgt.AddToJSon('bloc', SupplierCity);//BillCity
    //     JSonMgt.AddToJSon('bdst', '');
    //     IF State2.GET(Cust."State Code") THEN;
    //     JSonMgt.AddToJSon('bstcd', State2."State Code (GST Reg. No.)");
    //     JSonMgt.AddToJSon('bpin', BillPostCode);
    //     IF Ph <> '' THEN
    //         JSonMgt.AddToJSon('bph', Ph)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('bph', 'null');
    //     IF Em <> '' THEN
    //         JSonMgt.AddToJSon('bem', Em)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('bem', 'null');
    //     JSonMgt.AddToJSonRaw('dgstin', 'null');
    //     JSonMgt.AddToJSonRaw('dtrdNm', 'null');
    //     JSonMgt.AddToJSonRaw('dlglNm', 'null');
    //     JSonMgt.AddToJSonRaw('dbnm', 'null');
    //     JSonMgt.AddToJSonRaw('dflno', 'null');
    //     JSonMgt.AddToJSonRaw('dloc', 'null');
    //     JSonMgt.AddToJSonRaw('ddst', 'null');
    //     JSonMgt.AddToJSonRaw('dstcd', 'null');
    //     JSonMgt.AddToJSonRaw('dpin', 'null');
    //     JSonMgt.AddToJSonRaw('dph', 'null');
    //     JSonMgt.AddToJSonRaw('dem', 'null');
    //     IF SalesCrMemoHeader."Ship-to Code" = '' THEN BEGIN
    //         JSonMgt.AddToJSonRaw('togstin', 'null');
    //         JSonMgt.AddToJSonRaw('totrdNm', 'null');
    //         JSonMgt.AddToJSonRaw('tolglNm', 'null');
    //         JSonMgt.AddToJSonRaw('tobnm', 'null');
    //         JSonMgt.AddToJSonRaw('toflno', 'null');
    //         JSonMgt.AddToJSonRaw('toloc', 'null');
    //         JSonMgt.AddToJSonRaw('todst', 'null');
    //         JSonMgt.AddToJSonRaw('tostcd', 'null');
    //         JSonMgt.AddToJSonRaw('topin', 'null');
    //         IF ShipPh <> '' THEN
    //             JSonMgt.AddToJSonRaw('toph', 'null')
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toph', 'null');
    //         IF ShipEmail <> '' THEN
    //             JSonMgt.AddToJSonRaw('toem', 'null')
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toem', 'null');
    //         JSonMgt.AddToJSonRaw('sbnum', 'null');
    //         JSonMgt.AddToJSonRaw('sbdt', 'null');
    //         JSonMgt.AddToJSonRaw('port', 'null');
    //         JSonMgt.AddToJSonRaw('expduty', 0);
    //         JSonMgt.AddToJSonRaw('cntcd', 'null');
    //         JSonMgt.AddToJSonRaw('forCur', 'null');
    //         JSonMgt.AddToJSonRaw('invForCur', 'null');
    //         JSonMgt.AddToJSon('taxSch', 'GST');
    //     END;
    //     IF SalesCrMemoHeader."Ship-to Code" <> '' THEN BEGIN
    //         JSonMgt.AddToJSon('togstin', Gstin);
    //         JSonMgt.AddToJSon('totrdNm', ShipTrdNm);
    //         JSonMgt.AddToJSon('tolglNm', ShipTrdNm);
    //         JSonMgt.AddToJSon('tobnm', ShipBno);
    //         IF ShipBnm <> '' THEN
    //             JSonMgt.AddToJSon('toflno', ShipBnm)
    //         ELSE
    //             JSonMgt.AddToJSon('toflno', 'null');
    //         JSonMgt.AddToJSon('toloc', ShipDst);
    //         JSonMgt.AddToJSon('todst', ShipDst);
    //         JSonMgt.AddToJSon('tostcd', ShipStcd);
    //         JSonMgt.AddToJSon('topin', ShipPin);
    //         IF ShipPh <> '' THEN
    //             JSonMgt.AddToJSon('toph', ShipPh)
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toph', 'null');
    //         IF ShipEmail <> '' THEN
    //             JSonMgt.AddToJSon('toem', ShipEmail)
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toem', 'null');
    //         JSonMgt.AddToJSonRaw('sbnum', 'null');
    //         JSonMgt.AddToJSonRaw('sbdt', 'null');
    //         JSonMgt.AddToJSonRaw('port', 'null');
    //         JSonMgt.AddToJSonRaw('expduty', 0);
    //         JSonMgt.AddToJSonRaw('cntcd', 'null');
    //         JSonMgt.AddToJSonRaw('forCur', 'null');
    //         JSonMgt.AddToJSonRaw('invForCur', 'null');
    //         JSonMgt.AddToJSon('taxSch', 'GST')

    //     END;


    //     JSonMgt.AddToJSonRaw('totinvval', SalesCrMemoHeader."Amount to Customer");
    //     JSonMgt.AddToJSonRaw('totdisc', 0);
    //     JSonMgt.AddToJSonRaw('totfrt', 'null');
    //     JSonMgt.AddToJSonRaw('totins', 'null');
    //     JSonMgt.AddToJSonRaw('totpkg', 'null');
    //     JSonMgt.AddToJSonRaw('totothchrg', CalcTCSAmt(SalesCrMemoHeader."No."));
    //     IF AssVal <> 0 THEN
    //         JSonMgt.AddToJSonRaw('tottxval', AssVal)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('tottxval', AssVal2);
    //     JSonMgt.AddToJSonRaw('totiamt', IGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totcamt', CGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totsamt', SGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totcsamt', cessValue);
    //     JSonMgt.AddToJSonRaw('totstcsamt', StateCessValue);
    //     JSonMgt.AddToJSonRaw('rndOffAmt', '0');
    //     JSonMgt.AddToJSon('sec7act', 'N');
    //     JSonMgt.AddToJSonRaw('invStDt', 'null');
    //     JSonMgt.AddToJSonRaw('invEndDt', 'null');
    //     JSonMgt.AddToJSonRaw('invRmk', 'null');
    //     JSonMgt.AddToJSonRaw('omon', 'null');
    //     JSonMgt.AddToJSonRaw('odty', 'null');
    //     JSonMgt.AddToJSonRaw('oinvtyp', 'null');
    //     JSonMgt.AddToJSonRaw('octin', 'null');
    //     JSonMgt.AddToJSonRaw('userIRN', 'null');
    //     JSonMgt.AddToJSonRaw('payNm', 'null');
    //     JSonMgt.AddToJSonRaw('acctdet', 'null');
    //     JSonMgt.AddToJSonRaw('mode', 'null');
    //     JSonMgt.AddToJSonRaw('ifsc', 'null');
    //     JSonMgt.AddToJSonRaw('payTerm', 'null');
    //     JSonMgt.AddToJSonRaw('payInstr', 'null');
    //     JSonMgt.AddToJSonRaw('crTrn', 'null');
    //     JSonMgt.AddToJSonRaw('dirDr', 'null');
    //     JSonMgt.AddToJSonRaw('crDay', 'null');
    //     JSonMgt.AddToJSonRaw('balAmt', 'null');
    //     JSonMgt.AddToJSonRaw('paidAmt', 'null');
    //     JSonMgt.AddToJSonRaw('payDueDt', 'null');
    //     JSonMgt.AddToJSonRaw('transId', 'null');
    //     JSonMgt.AddToJSon('subSplyTyp', 'Supply');
    //     JSonMgt.AddToJSonRaw('subSplyDes', 'null');
    //     JSonMgt.AddToJSonRaw('kdrefinum', 'null');
    //     JSonMgt.AddToJSonRaw('kdrefidt', 'null');
    //     JSonMgt.AddToJSonRaw('transMode', 'null');
    //     JSonMgt.AddToJSonRaw('vehTyp', 'null');
    //     JSonMgt.AddToJSonRaw('transDist', 'null');
    //     JSonMgt.AddToJSonRaw('transName', 'null');
    //     JSonMgt.AddToJSonRaw('transDocNo', 'null');
    //     JSonMgt.AddToJSonRaw('transdocdate', 'null');
    //     JSonMgt.AddToJSonRaw('vehNo', 'null');
    //     JSonMgt.AddToJSonRaw('clmrfnd', 'null');
    //     JSonMgt.AddToJSonRaw('rfndelg', 'null');
    //     JSonMgt.AddToJSonRaw('boef', 'null');
    //     JSonMgt.AddToJSonRaw('fy', 'null');
    //     JSonMgt.AddToJSonRaw('refnum', 'null');
    //     JSonMgt.AddToJSonRaw('pdt', 'null');
    //     JSonMgt.AddToJSonRaw('ivst', 'null');
    //     JSonMgt.AddToJSonRaw('cptycde', 'null');
    //     JSonMgt.AddToJSon('gen1', 'abcd');
    //     JSonMgt.AddToJSon('gen2', 'abcd');
    //     JSonMgt.AddToJSon('gen3', 'abcd');
    //     JSonMgt.AddToJSon('gen4', 'abcd');
    //     JSonMgt.AddToJSon('gen5', 'abcd');
    //     JSonMgt.AddToJSon('gen6', 'abcd');
    //     JSonMgt.AddToJSon('gen7', 'abcd');
    //     JSonMgt.AddToJSon('gen8', 'abcd');
    //     JSonMgt.AddToJSon('gen9', 'abcd');
    //     JSonMgt.AddToJSon('gen10', 'abcd');
    //     JSonMgt.AddToJSon('gen11', 'abcd');
    //     JSonMgt.AddToJSon('gen12', 'abcd');
    //     JSonMgt.AddToJSon('gen13', 'abcd');
    //     JSonMgt.AddToJSon('gen14', 'abcd');
    //     JSonMgt.AddToJSon('gen15', 'abcd');
    //     JSonMgt.AddToJSon('gen16', 'abcd');
    //     JSonMgt.AddToJSon('gen17', 'abcd');
    //     JSonMgt.AddToJSon('gen18', 'abcd');
    //     JSonMgt.AddToJSon('gen19', 'abcd');
    //     JSonMgt.AddToJSon('gen20', 'abcd');
    //     JSonMgt.AddToJSon('gen21', 'abcd');
    //     JSonMgt.AddToJSon('gen22', 'abcd');
    //     JSonMgt.AddToJSon('gen23', 'abcd');
    //     JSonMgt.AddToJSon('gen24', 'abcd');
    //     JSonMgt.AddToJSon('gen25', 'abcd');
    //     JSonMgt.AddToJSon('gen26', 'abcd');
    //     JSonMgt.AddToJSon('gen27', 'abcd');
    //     JSonMgt.AddToJSon('gen28', 'abcd');
    //     JSonMgt.AddToJSon('gen29', 'abcd');
    //     JSonMgt.AddToJSon('gen30', 'abcd');
    //     JSonMgt.AddToJSon('pobewb', 'null');
    //     JSonMgt.AddToJSon('Pobret', 'null');
    //     JSonMgt.AddToJSon('tcsrt', 'null');
    //     JSonMgt.AddToJSon('tcsamt', '0');
    //     JSonMgt.AddToJSon('pretcs', '0');
    //     JSonMgt.AddToJSon('genIrn', 'true');
    //     JSonMgt.AddToJSon('genewb', 'N');
    //     JSonMgt.AddToJSon('signedDataReq', 'true');
    //     Sr := 0;
    //     SalesCrMemoLine3.RESET;
    //     SalesCrMemoLine3.SETFILTER("Document No.", '%1', SalesCrMemoHeader."No.");
    //     SalesCrMemoLine3.SETFILTER(Quantity, '<>%1', 0);
    //     SalesCrMemoLine3.SETFILTER("No.", '<>%1', '41-22-1200');
    //     IF SalesCrMemoLine3.FINDFIRST THEN BEGIN
    //         JSonMgt.StartJsonArray2('itemList');
    //         REPEAT
    //             //MESSAGE('%1',SalesCrMemoLine3."Line No.");
    //             Sr += 1;
    //             // Dps
    //             SIL2.RESET;
    //             SIL2.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             SIL2.SETRANGE(SIL2.Type, SIL2.Type::Item);
    //             IF SIL2.FINDFIRST THEN
    //                 DescText := SIL2.Description;

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 CGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 CGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END ELSE BEGIN
    //                 CGSTRate := 0;
    //                 CGSTLineAmt := 0;
    //             END;

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 SGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 SGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END ELSE BEGIN
    //                 SGSTRate := 0;
    //                 SGSTLineAmt := 0;
    //             END;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 IGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 IGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END
    //             ELSE BEGIN
    //                 IGSTRate := 0;
    //                 IGSTLineAmt := 0;
    //             END;

    //             CesRt := 0;
    //             CesNonAdval := 0;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //                 IF DetailedGSTLedgerEntry."GST %" > 0 THEN
    //                     CesRt := DetailedGSTLedgerEntry."GST %"
    //                 ELSE
    //                     CesNonAdval := ABS(DetailedGSTLedgerEntry."GST Amount");

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //                 CesRt := DetailedGSTLedgerEntry."GST %";

    //             StateCes := 0;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code");
    //             IF DetailedGSTLedgerEntry.FINDSET THEN
    //                 REPEAT
    //                     IF NOT (DetailedGSTLedgerEntry."GST Component Code" IN ['CGST', 'SGST', 'IGST', 'CESS', 'INTERCESS'])
    //                     THEN
    //                         IF GSTComponent.GET(DetailedGSTLedgerEntry."GST Component Code") THEN
    //                             StateCes := DetailedGSTLedgerEntry."GST %";
    //                 UNTIL DetailedGSTLedgerEntry.NEXT = 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     CGSTAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 CGSTAmt := 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     SGSTAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 SGSTAmt := 0;
    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     IGSTAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 IGSTAmt := 0;

    //             CesAmt := 0;
    //             CesNonAdAmt := 0;
    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //             IF GSTLedgerEntry.FINDSET THEN
    //                 REPEAT
    //                     CesAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;

    //             //DetailedGSTLedgerEntry.SETRANGE("Document No.",SalesInvLine."Document No.");
    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //             IF GSTLedgerEntry.FINDFIRST THEN
    //                 REPEAT
    //                     CesAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", SalesCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
    //                         StCesAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END;
    //             AssValAmt := 0;
    //             TotalGSTAmt := 0;
    //             Disc := 0;
    //             SalesCrMemoLine.SETRANGE("Document No.", SalesCrMemoHeader."No.");
    //             IF SalesCrMemoLine.FINDSET THEN BEGIN
    //                 REPEAT
    //                     AssValAmt += SalesCrMemoLine."GST Base Amount";
    //                     TotalGSTAmt += SalesCrMemoLine."Total GST Amount";
    //                     //
    //                     Disc += SalesCrMemoLine."Inv. Discount Amount";
    //                 //       Disc += SalesCrMemoLine."Line Discount Amount";
    //                 UNTIL SalesCrMemoLine.NEXT = 0;
    //             END;
    //             PFAmt := 0;
    //             strucorddet.RESET;
    //             strucorddet.SETRANGE(strucorddet."Invoice No.", SalesCrMemoHeader."No.");
    //             strucorddet.SETFILTER(strucorddet."Tax/Charge Group", 'PACKING');
    //             IF strucorddet.FINDFIRST THEN
    //                 REPEAT
    //                     PFAmt := PFAmt + strucorddet.Amount;
    //                 UNTIL strucorddet.NEXT = 0;

    //             AssValAmt := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, SalesCrMemoHeader."Currency Code", AssVal, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
    //             TotalGSTAmt := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, SalesCrMemoHeader."Currency Code", TotGSTAmt, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

    //             Disc := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, SalesCrMemoHeader."Currency Code", Disc, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

    //             JSonMgt.StartJSon;
    //             JSonMgt.AddToJSonRaw('barcode', 'null');
    //             JSonMgt.AddToJSonRaw('bchExpDt', 'null');
    //             JSonMgt.AddToJSonRaw('bchWrDt', 'null');
    //             JSonMgt.AddToJSonRaw('bchnm', 'null');
    //             JSonMgt.AddToJSonRaw('camt', CGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('cesNonAdval', '0');
    //             JSonMgt.AddToJSonRaw('stCesNonAdvl', '0');
    //             JSonMgt.AddToJSonRaw('crt', CGSTRate);
    //             JSonMgt.AddToJSonRaw('csamt', '0');
    //             JSonMgt.AddToJSonRaw('csrt', '0');
    //             JSonMgt.AddToJSonRaw('disc', SalesCrMemoLine3."Inv. Discount Amount");
    //             // JSonMgt.AddToJSonRaw('disc',SalesCrMemoLine3."Line Discount Amount");
    //             JSonMgt.AddToJSonRaw('freeQty', '0');
    //             JSonMgt.AddToJSon('hsnCd', SalesCrMemoLine3."HSN/SAC Code");
    //             JSonMgt.AddToJSonRaw('iamt', IGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('irt', IGSTRate);
    //             JSonMgt.AddToJSonRaw('isServc', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen1', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen2', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen3', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen4', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen5', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen6', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen7', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen8', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen9', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen10', 'null');
    //             /// TaxableAmount :=GetTotalGSTBaseAmt(SalesCrMemoLine."Document No.",SalesInvLine."No.");
    //             DetailedGSTLedgerEntry2.RESET;
    //             DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesCrMemoLine3."No.");
    //             IF DetailedGSTLedgerEntry2.FINDFIRST THEN
    //                 JSonMgt.AddToJSonRaw('itmVal', (ABS(DetailedGSTLedgerEntry2."GST Base Amount") + SalesCrMemoLine3."Total GST Amount"))
    //             ELSE
    //                 JSonMgt.AddToJSonRaw('itmVal', SalesCrMemoLine3."Line Amount" - SalesCrMemoLine3."Inv. Discount Amount" + SalesCrMemoLine3."Charges To Customer");
    //             // JSonMgt.AddToJSonRaw('itmVal',SalesCrMemoLine3."Line Amount"-SalesCrMemoLine3."Line Discount Amount"+SalesCrMemoLine3."Charges To Customer");
    //             //Sr+=1;
    //             JSonMgt.AddToJSon('num', Sr);
    //             JSonMgt.AddToJSonRaw('ordLineRef', 'null');
    //             JSonMgt.AddToJSonRaw('orgCntry', 'null');
    //             JSonMgt.AddToJSonRaw('othchrg', 'null');
    //             JSonMgt.AddToJSon('prdDesc', SalesCrMemoLine3.Description);
    //             JSonMgt.AddToJSon('prdSlNo', 'null');
    //             JSonMgt.AddToJSonRaw('preTaxVal', '0');
    //             JSonMgt.AddToJSonRaw('qty', SalesCrMemoLine3.Quantity);
    //             JSonMgt.AddToJSonRaw('rt', '0');
    //             JSonMgt.AddToJSonRaw('samt', SGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('srt', SGSTRate);



    //             JSonMgt.AddToJSonRaw('stcsamt', '0');
    //             JSonMgt.AddToJSonRaw('stcsrt', '0');
    //             //IF SalesInvLine.Type=SalesInvLine.Type::Item THEN
    //             JSonMgt.AddToJSonRaw('sval', (SalesCrMemoLine3."Line Amount" + SalesCrMemoLine3."Charges To Customer"));//(TaxableAmount)

    //             JSonMgt.AddToJSonRaw('txp', 'null');
    //             //IF SalesInvLine."Total GST Amount" <>0 THEN BEGIN
    //             DetailedGSTLedgerEntry2.RESET;
    //             DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', SalesCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', SalesCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', SalesCrMemoLine3."No.");
    //             IF DetailedGSTLedgerEntry2.FINDFIRST THEN
    //                 JSonMgt.AddToJSonRaw('txval', ABS(DetailedGSTLedgerEntry2."GST Base Amount"))//TaxableAmount)
    //             ELSE
    //                 JSonMgt.AddToJSonRaw('txval', (SalesCrMemoLine3."Line Amount" +
    //                 SalesCrMemoLine."Charges To Customer") - SalesCrMemoLine3."Inv. Discount Amount");//TaxableAmount)
    //             IF SalesCrMemoLine.Type = SalesCrMemoLine.Type::Item THEN BEGIN
    //                 IF SalesCrMemoLine."Unit of Measure Code" = 'MT' THEN
    //                     JSonMgt.AddToJSon('unit', 'MTS')
    //                 ELSE
    //                     JSonMgt.AddToJSon('unit', SalesCrMemoLine3."Unit of Measure Code");
    //             END ELSE BEGIN
    //                 JSonMgt.AddToJSon('unit', 'OTH');
    //             END;
    //             JSonMgt.AddToJSonRaw('unitPrice', ROUND((SalesCrMemoLine3."Line Amount" - SalesCrMemoLine3."Inv. Discount Amount") / SalesCrMemoLine3.Quantity, 0.01));
    //             JSonMgt.EndJSon;
    //         UNTIL SalesCrMemoLine3.NEXT = 0;
    //     END;
    //     JSonMgt.EndJSonArray;


    //     JSonMgt.StartJsonArray2('invItmOtherDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('attNm', 'null');
    //     JSonMgt.AddToJSon('attVal', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invOthDocDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('url', 'null');
    //     JSonMgt.AddToJSon('docs', 'null');
    //     JSonMgt.AddToJSon('infoDtls', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invRefPreDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSonRaw('oinum', 'null');
    //     JSonMgt.AddToJSonRaw('oidt', 'null');
    //     JSonMgt.AddToJSonRaw('othRefNo', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invRefContDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSonRaw('raref', 'null');
    //     JSonMgt.AddToJSonRaw('radt', 'null');
    //     JSonMgt.AddToJSonRaw('tendref', 'null');
    //     JSonMgt.AddToJSonRaw('contref', 'null');
    //     JSonMgt.AddToJSonRaw('extref', 'null');
    //     JSonMgt.AddToJSonRaw('projref', 'null');
    //     JSonMgt.AddToJSonRaw('poref', 'null');
    //     JSonMgt.AddToJSonRaw('porefdt', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;
    //     JSonMgt.EndJSon;
    //     RequestText := RequestText.Copy(JSonMgt.GetJSon);
    //     MESSAGE('%1', RequestText);
    //     EWaySetup.GET;
    //     JSonMgt.UploadJSon2(EWaySetup."E- Invocie Url", RequestText, 'POST');
    //     MESSAGE('%1', RequestText);

    //     SalesCrMemoHeader."IRN Hash" := JSonMgt.ReadFirstJSonValue(RequestText, 'irn');
    //     SalesCrMemoHeader."Acknowledgement No." := JSonMgt.ReadFirstJSonValue(RequestText, 'ackNo');
    //     IF JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt') <> '' THEN BEGIN
    //         EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 1, 4));
    //         EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 6, 2));
    //         EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 9, 2));
    //         DateValue := DMY2DATE(intDay, intMonth, intYear);
    //         DateText := FORMAT(DateValue) + ' ' + FORMAT(TIME);
    //         EVALUATE(SalesCrMemoHeader."Acknowledgement Date", DateText);
    //     END;
    //     //EVALUATE(SalesInvoiceHeader."QR Code", JSonMgt.ReadFirstJSonValue(RequestText,'signedQrCode'));
    //     IF JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode') <> '' THEN BEGIN
    //         QRCodeFileName := GetQRCode(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'));
    //         QRCodeFileName := MoveToMagicPath(QRCodeFileName); // To avoid confirmation dialogue on RTC.
    //         CLEAR(TempBlob);
    //         TempBlob.CALCFIELDS(Blob);
    //         FileManagement.BLOBImport(TempBlob, QRCodeFileName);
    //         SalesCrMemoHeader."QR Code" := TempBlob.Blob;
    //     END;

    //     SalesCrMemoHeader.MODIFY;

    //     // Erase the temporary file.
    //     IF NOT ISSERVICETIER THEN
    //         IF EXISTS(QRCodeFileName) THEN
    //             ERASE(QRCodeFileName);
    // end;




    // procedure GetEPurchCreditMemo(PurchCrMemoHdr: Record 124)
    // var
    //     SGSTvalue1: Decimal;
    //     CGSTvalue1: Decimal;
    //     IGSTvalue1: Decimal;
    //     State2: Record State
    //     DescText: Text;
    //     PIL2: Record 125;
    //     TempBlob: Record "99008535";
    //     FieldRef: FieldRef;
    //     QRCodeInput: Text;
    //     QRCodeFileName: Text;
    //     intYear: Integer;
    //     intMonth: Integer;
    //     intDay: Integer;
    //     DateValue: Date;
    //     PurchCrMemoLine: Record "125";
    //     PurchCrMemoLine1: Record "125";
    //     PurchCrMemoLine3: Record "125";
    //     Vend: Record "23";
    // begin
    //     EWaySetup.GET;
    //     ComInfo.GET;
    //     IF RecLocation.GET(PurchCrMemoHdr."Location Code") THEN BEGIN
    //         SupplierGSTINNo := RecLocation."GST Registration No.";
    //         SupplierName := RecLocation.Name;
    //         SupplierAdd1 := RecLocation.Address;
    //         SupplierAdd2 := RecLocation."Address 2";
    //         SupplierCity := RecLocation.City;
    //         SupplierPinCode := COPYSTR(RecLocation."Post Code", 1, 6);
    //         RecState.GET(RecLocation."State Code");
    //         SupplierStateDesc := RecState."State Code (GST Reg. No.)"; //
    //         SupplierPhNo := COPYSTR(RecLocation."Phone No.", 1, 10);
    //         SupplierEmail := COPYSTR(RecLocation."E-Mail", 1, 50);
    //     END;

    //     WITH PurchCrMemoHdr DO BEGIN
    //         IF Vend.GET("Pay-to Vendor No.") THEN;
    //         CustGstin := Vend."GST Registration No.";
    //         TrdName := "Pay-to Name";
    //         BillAdd1 := "Pay-to Address";
    //         BillAdd2 := "Pay-to Address 2";
    //         BillCity := "Pay-to City";
    //         BillPostCode := COPYSTR("Pay-to Post Code", 1, 6);
    //         PurchCrMemoLine.SETRANGE("Document No.", "No.");
    //         PurchCrMemoLine.SETRANGE(Type, PurchCrMemoLine.Type::Item);
    //         IF PurchCrMemoLine.FINDFIRST THEN
    //             IF NOT ("GST Vendor Type" = "GST Vendor Type"::Exempted) THEN BEGIN
    //                 TESTFIELD(State);
    //                 State1.GET(State);
    //                 StateCode := State1."State Code (GST Reg. No.)";
    //             END ELSE
    //                 StateCode := '';
    //         IF Contact.GET("Pay-to Contact No.") THEN BEGIN
    //             Ph := COPYSTR(Contact."Phone No.", 1, 10);
    //             Em := COPYSTR(Contact."E-Mail", 1, 50);
    //         END ELSE BEGIN
    //             Ph := '';
    //             Em := '';
    //         END;
    //     END;

    //     IF (PurchCrMemoHdr."Ship-to Code" <> '') THEN BEGIN
    //         WITH PurchCrMemoHdr DO BEGIN
    //             ShipToAddr.GET("Pay-to Vendor No.", "Ship-to Code");
    //             IF ShipToAddr."GST Registration No." <> '' THEN
    //                 Gstin := ShipToAddr."GST Registration No."
    //             ELSE BEGIN
    //                 IF Vend.GET("Pay-to Vendor No.") THEN;
    //                 Gstin := Vend."GST Registration No.";
    //             END;
    //             ShipTrdNm := "Ship-to Name";
    //             ShipBno := "Ship-to Address";
    //             ShipBnm := "Ship-to Address 2";
    //             ShipDst := "Ship-to City";
    //             ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
    //             StateBuff.GET(State);
    //             ShipStcd := StateBuff."State Code (GST Reg. No.)";
    //             ShipPh := COPYSTR(ShipToAddr."Phone No.", 1, 10);
    //             ShipEmail := COPYSTR(ShipToAddr."E-Mail", 1, 50);
    //         END;
    //     END ELSE BEGIN
    //         WITH PurchCrMemoHdr DO BEGIN
    //             IF Vend.GET("Pay-to Vendor No.") THEN;
    //             Gstin := Vend."GST Registration No.";
    //             ShipTrdNm := "Ship-to Name";
    //             ShipBno := "Ship-to Address";
    //             ShipBnm := "Ship-to Address 2";
    //             ShipDst := "Ship-to City";
    //             ShipPin := COPYSTR("Ship-to Post Code", 1, 6);
    //             IF StateBuff.GET(Cust."State Code") THEN
    //                 ShipStcd := StateBuff."State Code (GST Reg. No.)";
    //             ShipPh := COPYSTR(Cust."Phone No.", 1, 10);
    //             ShipEmail := COPYSTR(Cust."E-Mail", 1, 50);
    //         END;
    //     END;


    //     GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             CGSTvalue1 += ABS(GSTLedgerEntry."GST Amount");
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         CGSTvalue1 := 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             SGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         SGSTvalue1 := 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             IGSTvalue1 += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END ELSE
    //         IGSTvalue1 := 0;

    //     StateCessValue := 0;
    //     GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //     IF GSTLedgerEntry.FINDSET THEN
    //         REPEAT
    //             StateCessValue += ABS(GSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;

    //     DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //     IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //         REPEAT
    //             IF DetailedGSTLedgerEntry."GST %" > 0 THEN
    //                 cessValue += ABS(DetailedGSTLedgerEntry."GST Amount")
    //         UNTIL GSTLedgerEntry.NEXT = 0;

    //     GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
    //     IF GSTLedgerEntry.FINDSET THEN BEGIN
    //         REPEAT
    //             IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
    //                 StCesVal += ABS(GSTLedgerEntry."GST Amount");
    //         UNTIL GSTLedgerEntry.NEXT = 0;
    //     END;

    //     TotGSTAmt := 0;
    //     Disc := 0;
    //     OtherCrg := 0;
    //     PurchCrMemoHdr.CALCFIELDS(PurchCrMemoHdr."Amount to Vendor");
    //     PurchCrMemoLine.RESET;
    //     PurchCrMemoLine.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     IF PurchCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             TotGSTAmt += PurchCrMemoLine."Total GST Amount";
    //             Disc1 += PurchCrMemoLine."Inv. Discount Amount";
    //             OtherCrg += PurchCrMemoLine."Charges To Vendor";
    //         UNTIL PurchCrMemoLine.NEXT = 0;
    //     END;

    //     AssVal := 0;
    //     AssVal2 := 0;
    //     PurchCrMemoLine.RESET;
    //     PurchCrMemoLine.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     PurchCrMemoLine.SETFILTER("Total GST Amount", '<>%1', 0);
    //     IF PurchCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             AssVal += PurchCrMemoLine."GST Base Amount";
    //         UNTIL PurchCrMemoLine.NEXT = 0;
    //     END;

    //     PurchCrMemoLine.RESET;
    //     PurchCrMemoLine.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     IF PurchCrMemoLine.FINDSET THEN BEGIN
    //         REPEAT
    //             AssVal2 += PurchCrMemoLine."Line Amount" - PurchCrMemoLine."Inv. Discount Amount" + PurchCrMemoLine."Charges To Vendor";
    //         UNTIL PurchCrMemoLine.NEXT = 0;
    //     END;


    //     fREIGHT := 0;
    //     PurchCrMemoLine1.RESET;
    //     PurchCrMemoLine1.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //     PurchCrMemoLine1.SETRANGE(Type, PurchCrMemoLine1.Type::"G/L Account");
    //     PurchCrMemoLine1.SETFILTER("No.", '%1|%2', '56-45-2700', '56-45-2701');
    //     IF PurchCrMemoLine1.FINDFIRST THEN
    //         fREIGHT := PurchCrMemoLine1.Amount;


    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('userGstin', SupplierGSTINNo);
    //     JSonMgt.AddToJSonRaw('pobCode', 'null');
    //     JSonMgt.AddToJSon('supplyType', 'O');
    //     IF CheckState(PurchCrMemoHdr."No.") THEN
    //         JSonMgt.AddToJSon('ntr', 'Intra')
    //     ELSE
    //         JSonMgt.AddToJSon('ntr', 'Inter');
    //     IF PurchCrMemoHdr."Invoice Type" = PurchCrMemoHdr."Invoice Type"::"Debit Note" THEN
    //         JSonMgt.AddToJSon('docType', 'D')
    //     ELSE
    //         JSonMgt.AddToJSon('docType', 'D');
    //     IF PurchCrMemoHdr."GST Vendor Type" = PurchCrMemoHdr."GST Vendor Type"::Unregistered THEN
    //         JSonMgt.AddToJSon('catg', 'B2CS')
    //     ELSE
    //         IF (PurchCrMemoHdr."GST Vendor Type" = PurchCrMemoHdr."GST Vendor Type"::Composite) OR (PurchCrMemoHdr."GST Vendor Type" = PurchCrMemoHdr."GST Vendor Type"::SEZ) THEN
    //             JSonMgt.AddToJSon('catg', 'SEWOP')
    //         ELSE
    //             JSonMgt.AddToJSon('catg', 'B2B');
    //     JSonMgt.AddToJSon('dst', 'O');
    //     IF PurchCrMemoHdr."Ship-to Code" <> '' THEN
    //         JSonMgt.AddToJSon('trnTyp', 'Pay To - Ship To')
    //     ELSE
    //         JSonMgt.AddToJSon('trnTyp', 'REG');
    //     JSonMgt.AddToJSon('no', PurchCrMemoHdr."No.");
    //     JSonMgt.AddToJSon('dt', FORMAT(PurchCrMemoHdr."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'));
    //     JSonMgt.AddToJSonRaw('refinum', 'null');
    //     JSonMgt.AddToJSonRaw('refidt', 'null');
    //     IF Vend.GET(PurchCrMemoHdr."Pay-to Vendor No.") THEN;
    //     IF State2.GET(Vend."State Code") THEN;
    //     JSonMgt.AddToJSon('pos', State2."State Code (GST Reg. No.)"); //'07'
    //     JSonMgt.AddToJSonRaw('diffprcnt', 'null');
    //     JSonMgt.AddToJSonRaw('etin', 'null');
    //     JSonMgt.AddToJSon('rchrg', 'N');
    //     JSonMgt.AddToJSon('sgstin', SupplierGSTINNo);
    //     JSonMgt.AddToJSon('strdNm', SupplierName);
    //     JSonMgt.AddToJSon('slglNm', SupplierName);
    //     JSonMgt.AddToJSon('sbnm', SupplierAdd1);
    //     IF SupplierAdd2 <> '' THEN
    //         JSonMgt.AddToJSon('sflno', SupplierAdd2)
    //     ELSE
    //         JSonMgt.AddToJSon('sflno', 'SupplierAdd2');

    //     JSonMgt.AddToJSon('sloc', SupplierCity);
    //     JSonMgt.AddToJSon('sdst', '');
    //     JSonMgt.AddToJSon('sstcd', SupplierStateDesc);//);
    //     JSonMgt.AddToJSon('spin', SupplierPinCode);
    //     JSonMgt.AddToJSon('sph', SupplierPhNo);
    //     JSonMgt.AddToJSon('sem', SupplierEmail);
    //     IF PurchCrMemoHdr."GST Vendor Type" = PurchCrMemoHdr."GST Vendor Type"::Unregistered THEN
    //         JSonMgt.AddToJSon('bgstin', 'URP')
    //     ELSE
    //         JSonMgt.AddToJSon('bgstin', CustGstin);
    //     JSonMgt.AddToJSon('btrdNm', TrdName);
    //     JSonMgt.AddToJSon('blglNm', TrdName);
    //     JSonMgt.AddToJSon('bbnm', BillAdd1);
    //     IF BillAdd2 <> '' THEN
    //         JSonMgt.AddToJSon('bflno', BillAdd2)
    //     ELSE
    //         JSonMgt.AddToJSon('bflno', 'null');
    //     JSonMgt.AddToJSon('bloc', SupplierCity);//BillCity
    //     JSonMgt.AddToJSon('bdst', '');
    //     IF State2.GET(Cust."State Code") THEN;
    //     JSonMgt.AddToJSon('bstcd', State2."State Code (GST Reg. No.)");
    //     JSonMgt.AddToJSon('bpin', BillPostCode);
    //     IF Ph <> '' THEN
    //         JSonMgt.AddToJSon('bph', Ph)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('bph', 'null');
    //     IF Em <> '' THEN
    //         JSonMgt.AddToJSon('bem', Em)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('bem', 'null');
    //     JSonMgt.AddToJSonRaw('dgstin', 'null');
    //     JSonMgt.AddToJSonRaw('dtrdNm', 'null');
    //     JSonMgt.AddToJSonRaw('dlglNm', 'null');
    //     JSonMgt.AddToJSonRaw('dbnm', 'null');
    //     JSonMgt.AddToJSonRaw('dflno', 'null');
    //     JSonMgt.AddToJSonRaw('dloc', 'null');
    //     JSonMgt.AddToJSonRaw('ddst', 'null');
    //     JSonMgt.AddToJSonRaw('dstcd', 'null');
    //     JSonMgt.AddToJSonRaw('dpin', 'null');
    //     JSonMgt.AddToJSonRaw('dph', 'null');
    //     JSonMgt.AddToJSonRaw('dem', 'null');
    //     IF PurchCrMemoHdr."Ship-to Code" = '' THEN BEGIN
    //         JSonMgt.AddToJSonRaw('togstin', 'null');
    //         JSonMgt.AddToJSonRaw('totrdNm', 'null');
    //         JSonMgt.AddToJSonRaw('tolglNm', 'null');
    //         JSonMgt.AddToJSonRaw('tobnm', 'null');
    //         JSonMgt.AddToJSonRaw('toflno', 'null');
    //         JSonMgt.AddToJSonRaw('toloc', 'null');
    //         JSonMgt.AddToJSonRaw('todst', 'null');
    //         JSonMgt.AddToJSonRaw('tostcd', 'null');
    //         JSonMgt.AddToJSonRaw('topin', 'null');
    //         IF ShipPh <> '' THEN
    //             JSonMgt.AddToJSonRaw('toph', 'null')
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toph', 'null');
    //         IF ShipEmail <> '' THEN
    //             JSonMgt.AddToJSonRaw('toem', 'null')
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toem', 'null');
    //         JSonMgt.AddToJSonRaw('sbnum', 'null');
    //         JSonMgt.AddToJSonRaw('sbdt', 'null');
    //         JSonMgt.AddToJSonRaw('port', 'null');
    //         JSonMgt.AddToJSonRaw('expduty', 0);
    //         JSonMgt.AddToJSonRaw('cntcd', 'null');
    //         JSonMgt.AddToJSonRaw('forCur', 'null');
    //         JSonMgt.AddToJSonRaw('invForCur', 'null');
    //         JSonMgt.AddToJSon('taxSch', 'GST');
    //     END;
    //     IF PurchCrMemoHdr."Ship-to Code" <> '' THEN BEGIN
    //         JSonMgt.AddToJSon('togstin', Gstin);
    //         JSonMgt.AddToJSon('totrdNm', ShipTrdNm);
    //         JSonMgt.AddToJSon('tolglNm', ShipTrdNm);
    //         JSonMgt.AddToJSon('tobnm', ShipBno);
    //         IF ShipBnm <> '' THEN
    //             JSonMgt.AddToJSon('toflno', ShipBnm)
    //         ELSE
    //             JSonMgt.AddToJSon('toflno', 'null');
    //         JSonMgt.AddToJSon('toloc', ShipDst);
    //         JSonMgt.AddToJSon('todst', ShipDst);
    //         JSonMgt.AddToJSon('tostcd', ShipStcd);
    //         JSonMgt.AddToJSon('topin', ShipPin);
    //         IF ShipPh <> '' THEN
    //             JSonMgt.AddToJSon('toph', ShipPh)
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toph', 'null');
    //         IF ShipEmail <> '' THEN
    //             JSonMgt.AddToJSon('toem', ShipEmail)
    //         ELSE
    //             JSonMgt.AddToJSonRaw('toem', 'null');
    //         JSonMgt.AddToJSonRaw('sbnum', 'null');
    //         JSonMgt.AddToJSonRaw('sbdt', 'null');
    //         JSonMgt.AddToJSonRaw('port', 'null');
    //         JSonMgt.AddToJSonRaw('expduty', 0);
    //         JSonMgt.AddToJSonRaw('cntcd', 'null');
    //         JSonMgt.AddToJSonRaw('forCur', 'null');
    //         JSonMgt.AddToJSonRaw('invForCur', 'null');
    //         JSonMgt.AddToJSon('taxSch', 'GST')

    //     END;


    //     JSonMgt.AddToJSonRaw('totinvval', PurchCrMemoHdr."Amount to Vendor");
    //     JSonMgt.AddToJSonRaw('totdisc', 0);
    //     JSonMgt.AddToJSonRaw('totfrt', 'null');
    //     JSonMgt.AddToJSonRaw('totins', 'null');
    //     JSonMgt.AddToJSonRaw('totpkg', 'null');
    //     JSonMgt.AddToJSonRaw('totothchrg', CalcTCSAmt(PurchCrMemoHdr."No."));
    //     IF AssVal <> 0 THEN
    //         JSonMgt.AddToJSonRaw('tottxval', AssVal)
    //     ELSE
    //         JSonMgt.AddToJSonRaw('tottxval', AssVal2);
    //     JSonMgt.AddToJSonRaw('totiamt', IGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totcamt', CGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totsamt', SGSTvalue1);
    //     JSonMgt.AddToJSonRaw('totcsamt', cessValue);
    //     JSonMgt.AddToJSonRaw('totstcsamt', StateCessValue);
    //     JSonMgt.AddToJSonRaw('rndOffAmt', '0');
    //     JSonMgt.AddToJSon('sec7act', 'N');
    //     JSonMgt.AddToJSonRaw('invStDt', 'null');
    //     JSonMgt.AddToJSonRaw('invEndDt', 'null');
    //     JSonMgt.AddToJSonRaw('invRmk', 'null');
    //     JSonMgt.AddToJSonRaw('omon', 'null');
    //     JSonMgt.AddToJSonRaw('odty', 'null');
    //     JSonMgt.AddToJSonRaw('oinvtyp', 'null');
    //     JSonMgt.AddToJSonRaw('octin', 'null');
    //     JSonMgt.AddToJSonRaw('userIRN', 'null');
    //     JSonMgt.AddToJSonRaw('payNm', 'null');
    //     JSonMgt.AddToJSonRaw('acctdet', 'null');
    //     JSonMgt.AddToJSonRaw('mode', 'null');
    //     JSonMgt.AddToJSonRaw('ifsc', 'null');
    //     JSonMgt.AddToJSonRaw('payTerm', 'null');
    //     JSonMgt.AddToJSonRaw('payInstr', 'null');
    //     JSonMgt.AddToJSonRaw('crTrn', 'null');
    //     JSonMgt.AddToJSonRaw('dirDr', 'null');
    //     JSonMgt.AddToJSonRaw('crDay', 'null');
    //     JSonMgt.AddToJSonRaw('balAmt', 'null');
    //     JSonMgt.AddToJSonRaw('paidAmt', 'null');
    //     JSonMgt.AddToJSonRaw('payDueDt', 'null');
    //     JSonMgt.AddToJSonRaw('transId', 'null');
    //     JSonMgt.AddToJSon('subSplyTyp', 'Supply');
    //     JSonMgt.AddToJSonRaw('subSplyDes', 'null');
    //     JSonMgt.AddToJSonRaw('kdrefinum', 'null');
    //     JSonMgt.AddToJSonRaw('kdrefidt', 'null');
    //     JSonMgt.AddToJSonRaw('transMode', 'null');
    //     JSonMgt.AddToJSonRaw('vehTyp', 'null');
    //     JSonMgt.AddToJSonRaw('transDist', 'null');
    //     JSonMgt.AddToJSonRaw('transName', 'null');
    //     JSonMgt.AddToJSonRaw('transDocNo', 'null');
    //     JSonMgt.AddToJSonRaw('transdocdate', 'null');
    //     JSonMgt.AddToJSonRaw('vehNo', 'null');
    //     JSonMgt.AddToJSonRaw('clmrfnd', 'null');
    //     JSonMgt.AddToJSonRaw('rfndelg', 'null');
    //     JSonMgt.AddToJSonRaw('boef', 'null');
    //     JSonMgt.AddToJSonRaw('fy', 'null');
    //     JSonMgt.AddToJSonRaw('refnum', 'null');
    //     JSonMgt.AddToJSonRaw('pdt', 'null');
    //     JSonMgt.AddToJSonRaw('ivst', 'null');
    //     JSonMgt.AddToJSonRaw('cptycde', 'null');
    //     JSonMgt.AddToJSon('gen1', 'abcd');
    //     JSonMgt.AddToJSon('gen2', 'abcd');
    //     JSonMgt.AddToJSon('gen3', 'abcd');
    //     JSonMgt.AddToJSon('gen4', 'abcd');
    //     JSonMgt.AddToJSon('gen5', 'abcd');
    //     JSonMgt.AddToJSon('gen6', 'abcd');
    //     JSonMgt.AddToJSon('gen7', 'abcd');
    //     JSonMgt.AddToJSon('gen8', 'abcd');
    //     JSonMgt.AddToJSon('gen9', 'abcd');
    //     JSonMgt.AddToJSon('gen10', 'abcd');
    //     JSonMgt.AddToJSon('gen11', 'abcd');
    //     JSonMgt.AddToJSon('gen12', 'abcd');
    //     JSonMgt.AddToJSon('gen13', 'abcd');
    //     JSonMgt.AddToJSon('gen14', 'abcd');
    //     JSonMgt.AddToJSon('gen15', 'abcd');
    //     JSonMgt.AddToJSon('gen16', 'abcd');
    //     JSonMgt.AddToJSon('gen17', 'abcd');
    //     JSonMgt.AddToJSon('gen18', 'abcd');
    //     JSonMgt.AddToJSon('gen19', 'abcd');
    //     JSonMgt.AddToJSon('gen20', 'abcd');
    //     JSonMgt.AddToJSon('gen21', 'abcd');
    //     JSonMgt.AddToJSon('gen22', 'abcd');
    //     JSonMgt.AddToJSon('gen23', 'abcd');
    //     JSonMgt.AddToJSon('gen24', 'abcd');
    //     JSonMgt.AddToJSon('gen25', 'abcd');
    //     JSonMgt.AddToJSon('gen26', 'abcd');
    //     JSonMgt.AddToJSon('gen27', 'abcd');
    //     JSonMgt.AddToJSon('gen28', 'abcd');
    //     JSonMgt.AddToJSon('gen29', 'abcd');
    //     JSonMgt.AddToJSon('gen30', 'abcd');
    //     JSonMgt.AddToJSon('pobewb', 'null');
    //     JSonMgt.AddToJSon('Pobret', 'null');
    //     JSonMgt.AddToJSon('tcsrt', 'null');
    //     JSonMgt.AddToJSon('tcsamt', '0');
    //     JSonMgt.AddToJSon('pretcs', '0');
    //     JSonMgt.AddToJSon('genIrn', 'true');
    //     JSonMgt.AddToJSon('genewb', 'N');
    //     JSonMgt.AddToJSon('signedDataReq', 'true');
    //     Sr := 0;
    //     PurchCrMemoLine3.RESET;
    //     PurchCrMemoLine3.SETFILTER("Document No.", '%1', PurchCrMemoHdr."No.");
    //     PurchCrMemoLine3.SETFILTER(Quantity, '<>%1', 0);
    //     PurchCrMemoLine3.SETFILTER("No.", '<>%1', '41-22-1200');
    //     IF PurchCrMemoLine3.FINDFIRST THEN BEGIN
    //         JSonMgt.StartJsonArray2('itemList');
    //         REPEAT
    //             //MESSAGE('%1',SalesCrMemoLine3."Line No.");
    //             Sr += 1;
    //             PIL2.RESET;
    //             PIL2.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             PIL2.SETRANGE(Type, PIL2.Type::Item);
    //             IF PIL2.FINDFIRST THEN
    //                 DescText := PIL2.Description;

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 CGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 CGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END ELSE BEGIN
    //                 CGSTRate := 0;
    //                 CGSTLineAmt := 0;
    //             END;

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 SGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 SGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END ELSE BEGIN
    //                 SGSTRate := 0;
    //                 SGSTLineAmt := 0;
    //             END;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
    //                 IGSTRate := DetailedGSTLedgerEntry."GST %";
    //                 IGSTLineAmt := ABS(DetailedGSTLedgerEntry."GST Amount");
    //             END
    //             ELSE BEGIN
    //                 IGSTRate := 0;
    //                 IGSTLineAmt := 0;
    //             END;

    //             CesRt := 0;
    //             CesNonAdval := 0;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //                 IF DetailedGSTLedgerEntry."GST %" > 0 THEN
    //                     CesRt := DetailedGSTLedgerEntry."GST %"
    //                 ELSE
    //                     CesNonAdval := ABS(DetailedGSTLedgerEntry."GST Amount");

    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //             IF DetailedGSTLedgerEntry.FINDFIRST THEN
    //                 CesRt := DetailedGSTLedgerEntry."GST %";

    //             StateCes := 0;
    //             DetailedGSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry.SETRANGE("Document Line No.", PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry.SETRANGE("GST Component Code");
    //             IF DetailedGSTLedgerEntry.FINDSET THEN
    //                 REPEAT
    //                     IF NOT (DetailedGSTLedgerEntry."GST Component Code" IN ['CGST', 'SGST', 'IGST', 'CESS', 'INTERCESS'])
    //                     THEN
    //                         IF GSTComponent.GET(DetailedGSTLedgerEntry."GST Component Code") THEN
    //                             StateCes := DetailedGSTLedgerEntry."GST %";
    //                 UNTIL DetailedGSTLedgerEntry.NEXT = 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     CGSTAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 CGSTAmt := 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     SGSTAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 SGSTAmt := 0;
    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     IGSTAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END ELSE
    //                 IGSTAmt := 0;

    //             CesAmt := 0;
    //             CesNonAdAmt := 0;
    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
    //             IF GSTLedgerEntry.FINDSET THEN
    //                 REPEAT
    //                     CesAmt += ABS(GSTLedgerEntry."GST Amount")
    //                 UNTIL GSTLedgerEntry.NEXT = 0;

    //             //DetailedGSTLedgerEntry.SETRANGE("Document No.",SalesInvLine."Document No.");
    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
    //             IF GSTLedgerEntry.FINDFIRST THEN
    //                 REPEAT
    //                     CesAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;

    //             GSTLedgerEntry.SETRANGE("Document No.", PurchCrMemoLine3."Document No.");
    //             GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST|<>SGST|<>IGST|<>CESS|<>INTERCESS');
    //             IF GSTLedgerEntry.FINDSET THEN BEGIN
    //                 REPEAT
    //                     IF GSTComponent.GET(GSTLedgerEntry."GST Component Code") THEN
    //                         StCesAmt += ABS(GSTLedgerEntry."GST Amount");
    //                 UNTIL GSTLedgerEntry.NEXT = 0;
    //             END;
    //             AssValAmt := 0;
    //             TotalGSTAmt := 0;
    //             Disc := 0;
    //             PurchCrMemoLine.SETRANGE("Document No.", PurchCrMemoHdr."No.");
    //             IF PurchCrMemoLine.FINDSET THEN BEGIN
    //                 REPEAT
    //                     AssValAmt += PurchCrMemoLine."GST Base Amount";
    //                     TotalGSTAmt += PurchCrMemoLine."Total GST Amount";
    //                     Disc += PurchCrMemoLine."Inv. Discount Amount";
    //                 UNTIL PurchCrMemoLine.NEXT = 0;
    //             END;
    //             PFAmt := 0;
    //             strucorddet.RESET;
    //             strucorddet.SETRANGE(strucorddet."Invoice No.", PurchCrMemoHdr."No.");
    //             strucorddet.SETFILTER(strucorddet."Tax/Charge Group", 'PACKING');
    //             IF strucorddet.FINDFIRST THEN
    //                 REPEAT
    //                     PFAmt := PFAmt + strucorddet.Amount;
    //                 UNTIL strucorddet.NEXT = 0;

    //             AssValAmt := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, PurchCrMemoHdr."Currency Code", AssVal, PurchCrMemoHdr."Currency Factor"), 0.01, '=');
    //             TotalGSTAmt := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, PurchCrMemoHdr."Currency Code", TotGSTAmt, PurchCrMemoHdr."Currency Factor"), 0.01, '=');

    //             Disc := ROUND(
    //                 CurrExchRate.ExchangeAmtFCYToLCY(
    //                   WORKDATE, PurchCrMemoHdr."Currency Code", Disc, PurchCrMemoHdr."Currency Factor"), 0.01, '=');

    //             JSonMgt.StartJSon;
    //             JSonMgt.AddToJSonRaw('barcode', 'null');
    //             JSonMgt.AddToJSonRaw('bchExpDt', 'null');
    //             JSonMgt.AddToJSonRaw('bchWrDt', 'null');
    //             JSonMgt.AddToJSonRaw('bchnm', 'null');
    //             JSonMgt.AddToJSonRaw('camt', CGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('cesNonAdval', '0');
    //             JSonMgt.AddToJSonRaw('stCesNonAdvl', '0');
    //             JSonMgt.AddToJSonRaw('crt', CGSTRate);
    //             JSonMgt.AddToJSonRaw('csamt', '0');
    //             JSonMgt.AddToJSonRaw('csrt', '0');
    //             JSonMgt.AddToJSonRaw('disc', PurchCrMemoLine3."Inv. Discount Amount");
    //             JSonMgt.AddToJSonRaw('freeQty', '0');
    //             JSonMgt.AddToJSon('hsnCd', PurchCrMemoLine3."HSN/SAC Code");
    //             JSonMgt.AddToJSonRaw('iamt', IGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('irt', IGSTRate);
    //             JSonMgt.AddToJSonRaw('isServc', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen1', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen2', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen3', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen4', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen5', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen6', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen7', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen8', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen9', 'null');
    //             JSonMgt.AddToJSonRaw('itmgen10', 'null');
    //             /// TaxableAmount :=GetTotalGSTBaseAmt(SalesCrMemoLine."Document No.",SalesInvLine."No.");
    //             DetailedGSTLedgerEntry2.RESET;
    //             DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', PurchCrMemoLine3."No.");
    //             IF DetailedGSTLedgerEntry2.FINDFIRST THEN
    //                 JSonMgt.AddToJSonRaw('itmVal', (ABS(DetailedGSTLedgerEntry2."GST Base Amount") + PurchCrMemoLine3."Total GST Amount"))
    //             ELSE
    //                 JSonMgt.AddToJSonRaw('itmVal', PurchCrMemoLine3."Line Amount" - PurchCrMemoLine3."Inv. Discount Amount" + PurchCrMemoLine3."Charges To Vendor");
    //             //Sr+=1;
    //             JSonMgt.AddToJSon('num', Sr);
    //             JSonMgt.AddToJSonRaw('ordLineRef', 'null');
    //             JSonMgt.AddToJSonRaw('orgCntry', 'null');
    //             JSonMgt.AddToJSonRaw('othchrg', 'null');
    //             JSonMgt.AddToJSon('prdDesc', PurchCrMemoLine3.Description);
    //             JSonMgt.AddToJSon('prdSlNo', 'null');
    //             JSonMgt.AddToJSonRaw('preTaxVal', '0');
    //             JSonMgt.AddToJSonRaw('qty', PurchCrMemoLine3.Quantity);
    //             JSonMgt.AddToJSonRaw('rt', '0');
    //             JSonMgt.AddToJSonRaw('samt', SGSTLineAmt);
    //             JSonMgt.AddToJSonRaw('srt', SGSTRate);



    //             JSonMgt.AddToJSonRaw('stcsamt', '0');
    //             JSonMgt.AddToJSonRaw('stcsrt', '0');
    //             //IF SalesInvLine.Type=SalesInvLine.Type::Item THEN
    //             JSonMgt.AddToJSonRaw('sval', (PurchCrMemoLine3."Line Amount" + PurchCrMemoLine3."Charges To Vendor"));//(TaxableAmount)

    //             JSonMgt.AddToJSonRaw('txp', 'null');
    //             //IF SalesInvLine."Total GST Amount" <>0 THEN BEGIN
    //             DetailedGSTLedgerEntry2.RESET;
    //             DetailedGSTLedgerEntry2.SETFILTER("Document No.", '%1', PurchCrMemoLine3."Document No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("Document Line No.", '%1', PurchCrMemoLine3."Line No.");
    //             DetailedGSTLedgerEntry2.SETFILTER("No.", '%1', PurchCrMemoLine3."No.");
    //             IF DetailedGSTLedgerEntry2.FINDFIRST THEN
    //                 JSonMgt.AddToJSonRaw('txval', ABS(DetailedGSTLedgerEntry2."GST Base Amount"))//TaxableAmount)
    //             ELSE
    //                 JSonMgt.AddToJSonRaw('txval', (PurchCrMemoLine3."Line Amount" +
    //                 PurchCrMemoLine."Charges To Vendor") - PurchCrMemoLine3."Inv. Discount Amount");//TaxableAmount)
    //             IF PurchCrMemoLine.Type = PurchCrMemoLine.Type::Item THEN BEGIN
    //                 IF PurchCrMemoLine."Unit of Measure Code" = 'MT' THEN
    //                     JSonMgt.AddToJSon('unit', 'MTS')
    //                 ELSE
    //                     JSonMgt.AddToJSon('unit', PurchCrMemoLine3."Unit of Measure Code");
    //             END ELSE BEGIN
    //                 JSonMgt.AddToJSon('unit', 'OTH');
    //             END;
    //             JSonMgt.AddToJSonRaw('unitPrice', ROUND((PurchCrMemoLine3."Line Amount" - PurchCrMemoLine3."Inv. Discount Amount") / PurchCrMemoLine3.Quantity, 0.01));
    //             JSonMgt.EndJSon;
    //         UNTIL PurchCrMemoLine3.NEXT = 0;
    //     END;
    //     JSonMgt.EndJSonArray;


    //     JSonMgt.StartJsonArray2('invItmOtherDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('attNm', 'null');
    //     JSonMgt.AddToJSon('attVal', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invOthDocDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSon('url', 'null');
    //     JSonMgt.AddToJSon('docs', 'null');
    //     JSonMgt.AddToJSon('infoDtls', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invRefPreDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSonRaw('oinum', 'null');
    //     JSonMgt.AddToJSonRaw('oidt', 'null');
    //     JSonMgt.AddToJSonRaw('othRefNo', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;

    //     JSonMgt.StartJsonArray2('invRefContDtls');
    //     JSonMgt.StartJSon;
    //     JSonMgt.AddToJSonRaw('raref', 'null');
    //     JSonMgt.AddToJSonRaw('radt', 'null');
    //     JSonMgt.AddToJSonRaw('tendref', 'null');
    //     JSonMgt.AddToJSonRaw('contref', 'null');
    //     JSonMgt.AddToJSonRaw('extref', 'null');
    //     JSonMgt.AddToJSonRaw('projref', 'null');
    //     JSonMgt.AddToJSonRaw('poref', 'null');
    //     JSonMgt.AddToJSonRaw('porefdt', 'null');
    //     JSonMgt.EndJSon;
    //     JSonMgt.EndJSonArray;
    //     JSonMgt.EndJSon;
    //     RequestText := RequestText.Copy(JSonMgt.GetJSon);
    //     MESSAGE('%1', RequestText);

    //     EWaySetup.GET;
    //     JSonMgt.UploadJSon2(EWaySetup."E- Invocie Url", RequestText, 'POST');
    //     MESSAGE('%1', RequestText);

    //     //PurchCrMemoHdr."IRN Hash":= JSonMgt.ReadFirstJSonValue(RequestText,'irn');//21/07/23
    //     //PurchCrMemoHdr."Acknowledgement No." := JSonMgt.ReadFirstJSonValue(RequestText,'ackNo');//21/07/23
    //     IF JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt') <> '' THEN BEGIN
    //         EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 1, 4));
    //         EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 6, 2));
    //         EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 9, 2));
    //         DateValue := DMY2DATE(intDay, intMonth, intYear);
    //         DateText := FORMAT(DateValue) + ' ' + FORMAT(TIME);
    //         //EVALUATE(PurchCrMemoHdr."Acknowledgement Date",DateText);//21/07/23
    //     END;
    //     //EVALUATE(PurchCrMemoHdr."QR Code", JSonMgt.ReadFirstJSonValue(RequestText,'signedQrCode'));
    //     IF JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode') <> '' THEN BEGIN
    //         QRCodeFileName := GetQRCode(JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'));
    //         QRCodeFileName := MoveToMagicPath(QRCodeFileName); // To avoid confirmation dialogue on RTC.
    //         CLEAR(TempBlob);
    //         TempBlob.CALCFIELDS(Blob);
    //         FileManagement.BLOBImport(TempBlob, QRCodeFileName);
    //         //PurchCrMemoHdr."QR Code":=TempBlob.Blob;//21/07/23

    //         PurchCrMemoHdr.MODIFY;
    //     END;
    //     // Erase the temporary file.
    //     IF NOT ISSERVICETIER THEN
    //         IF EXISTS(QRCodeFileName) THEN
    //             ERASE(QRCodeFileName);
    // end;

    //Himanshu-- 231225

    procedure GETSalesInvQRCode(SalesInvoiceHeader: Record 112)
    var
        ShippingAgent: Record 291;
        intYear: Integer;
        intMonth: Integer;
        intDay: Integer;
        DateValue: Text;
        DateText: Text;
        ShiptoAddress: Record 222;
        CompanyInformation: Record 79;
        Customer: Record 18;
        JsonRequestText: Text;
        Text000901: Label 'docNum=%1&docType=RI&userGstin=%2&docDate=%3';
    begin
        EWaySetup.GET;
        RecLocation.GET(SalesInvoiceHeader."Location Code");
        SupplierGSTINNo := RecLocation."GST Registration No.";
        JsonRequestText := STRSUBSTNO(Text000901, SalesInvoiceHeader."No.", SupplierGSTINNo, FORMAT(SalesInvoiceHeader."Posting Date", 0, '<Day,2>/<Month,2>/<Year4>'));

        JSonMgt.UploadJSon3('https://api.irisgst.com/irisgst/onyx/irn/getIrnByDocDetails?' + JsonRequestText, RequestText, 'GET');

        IF JSonMgt.ReadFirstJSonValue(RequestText, 'status') = 'SUCCESS' THEN BEGIN
            SalesInvoiceHeader."IRN Hash" := JSonMgt.ReadFirstJSonValue(RequestText, 'irn');
            SalesInvoiceHeader."Acknowledgement No." := JSonMgt.ReadFirstJSonValue(RequestText, 'ackNo');
            IF JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt') <> '' THEN BEGIN
                EVALUATE(intYear, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 1, 4));
                EVALUATE(intMonth, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 6, 2));
                EVALUATE(intDay, COPYSTR(JSonMgt.ReadFirstJSonValue(RequestText, 'ackDt'), 9, 2));
                DateValue := FORMAT(DMY2DATE(intDay, intMonth, intYear)) + ' ' + FORMAT(TIME);
                EVALUATE(SalesInvoiceHeader."Acknowledgement Date", DateValue);
            END;
            IF SalesInvoiceHeader."Nature of Supply" = SalesInvoiceHeader."Nature of Supply"::B2B THEN BEGIN
                IF JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode') <> '' THEN
                    GenQRCode(SalesInvoiceHeader, JSonMgt.ReadFirstJSonValue(RequestText, 'signedQrCode'));
            END ELSE BEGIN
                IF SalesInvoiceHeader."Nature of Supply" = SalesInvoiceHeader."Nature of Supply"::B2C THEN BEGIN
                    IF JSonMgt.ReadFirstJSonValue(RequestText, 'qrCode') <> '' THEN
                        GenQRCode(SalesInvoiceHeader, JSonMgt.ReadFirstJSonValue(RequestText, 'qrCode'));
                END;
            END;
            MESSAGE('DONE..');

        END;
    end;


    procedure GenQRCode(SalesInvoiceHeader: Record 112; QRCode: Text)
    var

        TempBlob: Codeunit "Temp Blob";
        FieldRef: FieldRef;
        QRCodeInput: Text;
        QRCodeFileName: Text;
    begin
        QRCodeFileName := GetQRCode(QRCode);
        QRCodeFileName := MoveToMagicPath(QRCodeFileName);

        CLEAR(TempBlob);
        //TempBlob.CALCFIELDS(Blob);
        TemBlob.CreateInStream();
        FileManagement.BLOBImport(TempBlob, QRCodeFileName);
        SalesInvoiceHeader."QR Code".CreateOutStream(OutStream);
        ///SalesInvoiceHeader."e-Invoice Status" := SalesInvoiceHeader."e-Invoice Status"::"1";
        ////SalesInvoiceHeader."e-Invoice Response Error" := '';
        SalesInvoiceHeader.MODIFY;

        DownloadFromStream(InStream, '', '', '', QRCodeFileName);

        // IF NOT ISSERVICETIER THEN
        //     IF EXISTS(QRCodeFileName) THEN
        //         ERASE(QRCodeFileName);
    end;
}

