codeunit 50014 "Json Mgt forE Invoice"
{

    trigger OnRun()
    begin
    end;

    var
        // TempPostingExchField: Record 50385;
        EwaySetup: Record 50091;
        EInvoiceSetup: Record 50091;
        Instr: InStream;
        OutStr: OutStream;
        TempBlob: Codeunit "Temp Blob";
        JsonObject1: JsonObject;
        JsonArray1: JsonArray;

        JsonObjectHeader: JsonObject;
        JsonArrayHeader: JsonArray;
        IsBoolean: Boolean;
        JsonManagement: Codeunit "JSON Management";
    // JsonTextWriter: DotNet JsonTextWriter;
    // JsonTextReader: DotNet JsonTextReader;
    procedure Initialize()
    var
        //Formatting: DotNet Formatting;
        Formatting: Text;
    begin
        Clear(JsonObjectHeader);
        Clear(JsonObject1);
        Clear(JsonArray1);
        IsBoolean := false;
    end;

    procedure StartJSon()
    begin
        Clear(JsonObject1);
        IsBoolean := true;
    end;

    procedure StartJSonArray()
    begin
        Clear(JsonArray1);
    end;

    procedure AddToJSon(VariableName: Text; Variable: Variant)
    var
        Jsonobj: JsonObject;
    begin
        if IsBoolean then begin
            if JsonObject1.Contains(VariableName) then
                JsonObject1.Remove(VariableName);
            JsonObject1.Add(VariableName, FORMAT(Variable, 0, 9));
        end else begin
            if JsonObjectHeader.Contains(VariableName) then
                JsonObjectHeader.Remove(VariableName);
            JsonObjectHeader.Add(VariableName, FORMAT(Variable, 0, 9));
        end;
    end;

    procedure EndJSonArray()
    var
        JObj: JsonObject;
    begin
    end;

    procedure EndJSon()
    begin

        JsonArray1.Add(JsonObject1);
        Clear(JsonObject1);
        IsBoolean := false;
    end;

    procedure GetJSon() JSon: Text
    begin
        JsonObjectHeader.WriteTo(JSon);
        exit(JSon);

    end;


    // procedure ReadJSon(var String: text; var TempPostingExchField: Record 50385 temporary)
    // var
    //     // PrefixArray: DotNet Array;
    //     // PrefixString: DotNet String;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
    //     JsonObject: JsonObject;
    //     JsonArray: JsonArray;

    //     JsonToken: JsonToken;
    //     JsonManagement: Codeunit "JSON Management";
    //     ArrayJsonMgt: Codeunit "JSON Management";
    //     ObjectJsonMgt: Codeunit "JSON Management";
    //     LineNo: Integer;
    //     DataExchNo: Integer;
    //     TempJsonObject: Text;
    //     EntryNo: Integer;
    // // JsonToken: DotNet JsonToken;
    // // StringReader: DotNet StringReader;
    // begin

    //     JsonManagement.InitializeObject(String);
    //     if JsonManagement.GetArrayPropertyValueAsStringByName('TempPostingExchField', TempJsonObject) then begin
    //         ObjectJsonMgt.InitializeObject(TempJsonObject);

    //         TempPostingExchField.Init();
    //         ObjectJsonMgt.GetStringPropertyValueByName('Data Exch. No.', PropertyName);
    //         Evaluate(DataExchNo, PropertyName);
    //         TempPostingExchField.Validate("Data Exch. No.", DataExchNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Line No.', PropertyName);
    //         Evaluate(LineNo, PropertyName);
    //         TempPostingExchField.Validate("Line No.", LineNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Column No.', PropertyName);
    //         Evaluate(ColumnNo, PropertyName);
    //         TempPostingExchField.Validate("Column No.", ColumnNo);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Node ID', PropertyName);
    //         TempPostingExchField.Validate("Node ID", PropertyName);

    //         ObjectJsonMgt.GetStringPropertyValueByName('Entry No.', PropertyName);
    //         Evaluate(EntryNo, PropertyName);
    //         TempPostingExchField."Entry No." := EntryNo + 1;
    //         TempPostingExchField.Insert();

    //         ArrayJsonMgt.InitializeCollection(TempJsonObject);

    //         // PrefixArray := PrefixArray.CreateInstance(GETDOTNETTYPE(String), 1250);
    //         // StringReader := StringReader.StringReader(String); //moved from global to local
    //         // JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
    //         // WHILE JsonTextReader.Read DO
    //         //     CASE TRUE OF
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartObject) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartArray) = 0:
    //         //             BEGIN
    //         //                 InArray[JsonTextReader.Depth + 1] := TRUE;
    //         //                 ColumnNo := 0;
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.StartConstructor) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
    //         //             BEGIN
    //         //                 PrefixArray.SetValue(JsonTextReader.Value, JsonTextReader.Depth - 1);
    //         //                 IF JsonTextReader.Depth > 1 THEN BEGIN
    //         //                     PrefixString := PrefixString.Join('.', PrefixArray, 0, JsonTextReader.Depth - 1);
    //         //                     IF PrefixString.Length > 0 THEN
    //         //                         PropertyName := PrefixString.ToString + '.' + FORMAT(JsonTextReader.Value, 0, 9)
    //         //                     ELSE
    //         //                         PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //         //                 END ELSE
    //         //                     PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.String) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Integer) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Float) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Boolean) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Date) = 0,
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.Bytes) = 0:
    //         //             BEGIN
    //         //                 //IF NOT TempPostingExchField.GET(JsonTextReader.Depth,JsonTextReader.LineNumber,ColumnNo,PropertyName) THEN BEGIN
    //         //                 TempPostingExchField.INIT;
    //         //                 TempPostingExchField."Data Exch. No." := JsonTextReader.Depth;
    //         //                 TempPostingExchField."Line No." := JsonTextReader.LineNumber;
    //         //                 TempPostingExchField."Column No." := ColumnNo;
    //         //                 TempPostingExchField."Node ID" := PropertyName;
    //         //                 TempPostingExchField."Line Position" := JsonTextReader.LinePosition;
    //         //                 //MESSAGE('PropertyName = %1\\Value = %2',PropertyName,FORMAT(JsonTextReader.Value,0,9));
    //         //                 TempPostingExchField.Value := COPYSTR(FORMAT(JsonTextReader.Value, 0, 9), 1, 250);
    //         //                 TempPostingExchField."Data Exch. Line Def Code" := JsonTextReader.TokenType.ToString;
    //         //                 TempPostingExchField."Entry No." := TempPostingExchField."Entry No." + 1;
    //         //                 TempPostingExchField.INSERT;
    //         //                 //END;
    //         //             END;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndConstructor) = 0:
    //         //             ;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndArray) = 0:
    //         //             InArray[JsonTextReader.Depth + 1] := FALSE;
    //         //         JsonTextReader.TokenType.CompareTo(JsonToken.EndObject) = 0:
    //         //             IF JsonTextReader.Depth > 0 THEN
    //         //                 IF InArray[JsonTextReader.Depth] THEN ColumnNo += 1;
    //     END;
    // end;


    procedure ReadFirstJSonValue(var JsonText: Text; ParameterName: Text) ParameterValue: Text
    var
        PropertyName: Text;
        JsonToken: JsonToken;
        JsonObjectFirst: JsonObject;
        JsonValue: JsonValue;
        AccessToken: text;
        ResponseObj: JsonObject;
    begin
        //Clear(JsonToken);
        if JsonText = '' then
            Error('Json is Empty');

        if not JsonObjectFirst.ReadFrom(JsonText) then
            Error('Invalid JSON');

        if JsonObjectFirst.Get('response', JsonToken) then begin
            ResponseObj := JsonToken.AsObject();

            if ResponseObj.Get(ParameterName, JsonToken) then begin
                JsonValue := JsonToken.AsValue();
                exit(JsonValue.AsText());
            end;
        end;

        exit('');


        // if JsonObjectFirst.ReadFrom(JsonText) then begin

        //     if JsonObjectFirst.Get(ParameterName, JsonToken) then
        //         JsonText := JsonToken.AsValue().AsText();

        // end;

        // Message('Response %1', JsonText);
        // //Error('Invalid JSON');

        // if JsonObjectFirst.Get(ParameterName, JsonToken) then begin
        //     if JsonToken.IsValue() then begin
        //         JsonValue := JsonToken.AsValue().AsText();
        //         exit(JsonValue.AsText());
        //     end;
        // end;

        // exit('');

        // StringReader := StringReader.StringReader(String);
        // JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
        // WHILE JsonTextReader.Read DO
        //     CASE TRUE OF
        //         JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
        //             PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
        //         (PropertyName = ParameterName) AND NOT ISNULL(JsonTextReader.Value):
        //             BEGIN
        //                 ParameterValue := FORMAT(JsonTextReader.Value, 0, 9);
        //                 EXIT;
        //             END;
        //     END;
    end;


    procedure DownloadString(Url: Text; UserName: Text; Password: Text): Text
    var
        WebClient: HttpClient;
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        AuthText: Text;
        AuthBase64: Text;
        ResponseText: Text;
    // Credential: DotNet NetworkCredential;
    begin
        Request.SetRequestUri(Url);
        Request.Method := 'GET';

        AuthText := UserName + ':' + Password;
        //AuthBase64 := ToBase64.ConvertToBase64(AuthText);

        Request.GetHeaders(Headers);
        Headers.Add('Authorization', 'Basic ' + AuthText);

        Client.Send(Request, Response);
        if not Response.IsSuccessStatusCode() then
            Error('HTTP Error %1', Response.HttpStatusCode());

        Response.Content().ReadAs(ResponseText);
        exit(ResponseText);


        // Credential := Credential.NetworkCredential;
        // Credential.UserName := UserName;
        // Credential.Password := Password;

        // WebClient := WebClient.WebClient;
        // WebClient.Credentials := Credential;
        // EXIT(WebClient.DownloadString(Url));
    end;


    procedure CreateWebRequest(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        Headers: HttpHeaders;
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;
    begin
        EwaySetup.GET;
        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method(Method);

        HttpWebRequest.GetHeaders(Headers);
        //Headers.Clear();
        // Headers.Add('Accept', 'application/json');
        // Headers.Add('Content-Type', 'application/json');

        Headers.Add('x-auth-token', EwaySetup.Password1 + EwaySetup.Password2);
        Headers.Add('companyid', EwaySetup."Company ID");
        Headers.Add('product', 'TOPAZ');




        // HttpWebRequest := HttpWebRequest.Create(WebServiceURL);
        // ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;//TL12

        // HttpWebRequest.Method := Method;
        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 500000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('x-auth-token:' + EwaySetup.Password1 + EwaySetup.Password2);
        // HttpWebRequest.Headers.Add('companyid:' + EwaySetup."Company ID");
    end;


    procedure CreateCredentials(var HttpWebRequest: HttpRequestMessage; UserName: Text; Password: Text)
    var
        Headers: HttpHeaders;
        AuthText: Text;
        AuthBase64: Text;
    //Credential: DotNet NetworkCredential;
    begin

        AuthText := UserName + ':' + Password;
        //AuthBase64 := Base64.ConvertToBase64(AuthText);

        HttpWebRequest.GetHeaders(Headers);
        Headers.Add('Authorization', 'Basic ' + AuthText);
        // Credential := Credential.NetworkCredential;
        // Credential.UserName := UserName;
        // Credential.Password := Password;
        // HttpWebRequest.Credentials := Credential;
    end;


    procedure SetRequestStream(var HttpWebRequest: HttpRequestMessage; RequestText: Text)
    var
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Jsonobj: JsonObject;
    begin
        //Jsonobj.WriteTo(RequestText);
        Content.WriteFrom(RequestText);

        Content.GetHeaders(ContentHeaders);
        ContentHeaders.Clear();
        ContentHeaders.Add('Content-Type', 'application/json');
        HttpWebRequest.Content := Content;
    end;


    // StreamWriter: DotNet StreamWriter;
    // Encoding: DotNet Encoding;
    // begin
    //     // StreamWriter := StreamWriter.StreamWriter(HttpWebRequest.GetRequestStream, Encoding.GetEncoding('iso8859-1'));
    //     // StreamWriter.Write(String);
    //     // StreamWriter.Close;
    // end;


    procedure DoWebRequest(var HttpWebRequest: HttpRequestMessage; var HttpWebResponse: HttpResponseMessage; RequestText: Text)
    var
        Client: HttpClient;
        Header: HttpHeaders;
        Content: HttpContent;
    // NAVWebRequest: DotNet NAVWebRequest;
    // HttpWebException: DotNet WebException;
    // HttpWebRequestError: Label 'Error: %1\%2';
    begin
        if not Client.Send(HttpWebRequest, HttpWebResponse) then
            Error('Request failed');
        // NAVWebRequest := NAVWebRequest.NAVWebRequest;
        // IF NOT NAVWebRequest.doRequest(HttpWebRequest, HttpWebException, HttpWebResponse) THEN
        //     IF (IgnoreCode = '') OR (STRPOS(HttpWebException.Message, IgnoreCode) = 0) THEN
        //         ERROR(HttpWebRequestError, HttpWebException.Status.ToString, HttpWebException.Message);
    end;


    procedure GetResponseStream(var HttpWebResponse: HttpResponseMessage; var ResponseText: Text)
    var
        // StreamReader: DotNet StreamReader;
        // MemoryStream: DotNet MemoryStream;
        RequestText: Text;
    begin
        HttpWebResponse.Content.ReadAs(ResponseText);
        if not HttpWebResponse.IsSuccessStatusCode() then
            Error('Error: %1 %2', HttpWebResponse.HttpStatusCode, ResponseText);
        //Message('%1', StrLen(ResponseText));

    end;



    //Himanshu++ 251225

    // procedure GetValueFromJsonString(var String: Text; ParameterName: Text): Text
    // var
    //     JsonObj: JsonObject;
    //     JsonToken: JsonToken;
    //     TempPostingExchField: Record 50385;
    // begin
    //     ReadJSon(String, TempPostingExchField);
    //     EXIT(GetJsonValue(TempPostingExchField, ParameterName));
    // end;


    // procedure GetJsonValue(var TempPostingExchField: Record 50385 temporary; ParameterName: Text): Text
    // begin
    //     WITH TempPostingExchField DO BEGIN
    //         SETRANGE("Node ID", ParameterName);
    //         IF FINDFIRST THEN EXIT(Value);
    //     END;
    // end;


    // procedure AddDecToJSon(VariableName: Text; Variable: Text)
    // var
    //     JsonObjectDec: JsonObject;
    // begin
    //     JsonObjectDec.Add(VariableName, Variable);
    //     jsonobjecthdr.Add('AddDecToJSon', JsonObjectDec);

    //     // JsonTextWriter.WritePropertyName(VariableName);
    //     // JsonTextWriter.WriteValue(Variable);
    // end;


    // procedure AddNullToJSon(VariableName: Text)
    // var
    //     JsonObjectNull: JsonObject;
    // begin

    //     JsonObjectNull.Add(VariableName, 'null');
    //     JsonObjecthdr.Add('AddNullToJSon', JsonObjectNull);
    //     // JsonTextWriter.WritePropertyName(VariableName);
    //     // JsonTextWriter.WriteRawValue('null');
    // end;


    procedure CreateWebRequest2(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        HttpContent: HttpContent;
        HttpClient: HttpClient;
        Headers: HttpHeaders;
        HttpWebRequestMgt: Codeunit "Http Web Request Mgt.";
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;
    begin
        EInvoiceSetup.GET;
        ///HttpWebRequest := HttpWebRequest.Create(WebServiceURL);
        //ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;//TL12
        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method := Method;
        HttpWebRequest.GetHeaders(Headers);
        //Headers.Clear();

        // Headers.Add('Content-Type', 'application/json');
        Headers.Add('companyid', EInvoiceSetup."Company ID");
        //Headers.Add('x-auth-token', EInvoiceSetup."E-Password1" + EInvoiceSetup."E-Password2");
        Headers.Add('x-auth-token', EInvoiceSetup."Auth Token");
        Headers.Add('product', 'ONYX');
        // Headers.Add('product', 'TOPAZ')

        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 500000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('companyid:' + EInvoiceSetup."Company ID");
        // HttpWebRequest.Headers.Add('x-auth-token:' + EInvoiceSetup."E-Password1" + EInvoiceSetup."E-Password2");
        // HttpWebRequest.Headers.Add('product:ONYX');
    end;


    procedure UploadJSon2(WebServiceURL: Text; var RequestText: Text; Method: Text)
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        Response: HttpResponseMessage;
        ResponseText: Text;
        JsonBody: JsonObject;
        JSonMgt: Codeunit "Json Mgt forE Invoice";
        EWaySetup: Record "E-Invoice Setup2";
    begin
        // EInvoiceSetup.GET;

        // HttpWebRequest.SetRequestUri(WebServiceURL);
        // HttpWebRequest.Method := Method;

        // //   if (Method = 'POST') or (Method = 'PUT') then begin    //GET POST
        // Content.WriteFrom(RequestText);
        // Content.GetHeaders(Headers);
        // Headers.Clear();
        // Headers.Add('Content-Type', 'application/json');

        // Headers.Add('companyid', EInvoiceSetup."Company ID");
        // Headers.Add('x-auth-token', EInvoiceSetup."E-Password1" + EInvoiceSetup."E-Password2");
        // Headers.Add('product', 'ONYX');
        // HttpWebRequest.Content := Content;
        // end;

        // if not Client.Send(HttpWebRequest, HttpWebResponse) then
        //     Error('Web failed.');

        // HttpWebResponse.Content.ReadAs(ResponseText);
        // RequestText := ResponseText;

        CreateWebRequest2(HttpWebRequest, WebServiceURL, Method);
        SetRequestStream(HttpWebRequest, RequestText);
        DoWebRequest(HttpWebRequest, HttpWebResponse, RequestText);
        GetResponseStream(HttpWebResponse, ResponseText);
        RequestText := ResponseText;
    end;

    procedure UploadJSon(WebServiceURL: Text; var ResponseText: Text; Method: Text)
    var

        Client: HttpClient;
        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        Content: HttpContent;
        Headers: HttpHeaders;
    // HttpWebRequest: DotNet HttpWebRequest;
    // HttpWebResponse: DotNet WebResponse;
    begin

        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method := Method;

        // if Method <> 'POST' then begin    //GET POST
        Content.WriteFrom(ResponseText);
        Content.GetHeaders(Headers);
        Headers.Add('Content-Type', 'application/json');
        HttpWebRequest.Content := Content;
        // end;

        if not Client.Send(HttpWebRequest, HttpWebResponse) then
            Error('Web failed.');

        HttpWebResponse.Content.ReadAs(ResponseText);
        // CreateWebRequest(HttpWebRequest, WebServiceURL, Method);
        // SetRequestStream(HttpWebRequest, String);
        DoWebRequest(HttpWebRequest, HttpWebResponse, '');
        //GetResponseStream(HttpWebResponse, '');
    end;


    // procedure ReadJSon2(var String: Text; var TempPostingExchField: Record 50385 temporary)
    // var
    //     //PrefixArray: DotNet Array;
    //     PrefixArray: JsonArray;
    //     PrefixString: Text;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
    //     //JsonToken: DotNet JsonToken;
    //     JsonToken: JsonToken;
    // // StringReader: DotNet StringReader;
    // begin
    //     PrefixArray := PrefixArray.CreateInstance(GETDOTNETTYPE(String), 1250);
    //     StringReader := StringReader.StringReader(String); //moved from global to local
    //     JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
    //     WHILE JsonTextReader.Read DO
    //         CASE TRUE OF
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartObject) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartArray) = 0:
    //                 BEGIN
    //                     InArray[JsonTextReader.Depth + 1] := TRUE;
    //                     ColumnNo := 0;
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.StartConstructor) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
    //                 BEGIN
    //                     PrefixArray.SetValue(JsonTextReader.Value, JsonTextReader.Depth - 1);
    //                     IF JsonTextReader.Depth > 1 THEN BEGIN
    //                         PrefixString := PrefixString.Join('.', PrefixArray, 0, JsonTextReader.Depth - 1);
    //                         IF PrefixString.Length > 0 THEN
    //                             PropertyName := PrefixString.ToString + '.' + FORMAT(JsonTextReader.Value, 0, 9)
    //                         ELSE
    //                             PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //                     END ELSE
    //                         PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.String) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Integer) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Float) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Boolean) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Date) = 0,
    //             JsonTextReader.TokenType.CompareTo(JsonToken.Bytes) = 0:
    //                 BEGIN
    //                     TempPostingExchField."Data Exch. No." := JsonTextReader.Depth;
    //                     TempPostingExchField."Line No." := JsonTextReader.LineNumber;
    //                     TempPostingExchField."Column No." := ColumnNo;
    //                     TempPostingExchField."Node ID" := PropertyName;
    //                     TempPostingExchField.Value := FORMAT(JsonTextReader.Value, 0, 9);
    //                     TempPostingExchField."Data Exch. Line Def Code" := JsonTextReader.TokenType.ToString;
    //                     TempPostingExchField.INSERT;
    //                 END;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndConstructor) = 0:
    //                 ;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndArray) = 0:
    //                 InArray[JsonTextReader.Depth + 1] := FALSE;
    //             JsonTextReader.TokenType.CompareTo(JsonToken.EndObject) = 0:
    //                 IF JsonTextReader.Depth > 0 THEN
    //                     IF InArray[JsonTextReader.Depth] THEN ColumnNo += 1;
    //         END;
    // end;


    procedure StartJsonArray2(BranchName: Text)
    var
        jsonArr: JsonArray;
    begin
        Clear(JsonArray1);

        if JsonObjectHeader.Contains(BranchName) then
            JsonObjectHeader.Remove(BranchName);

        JsonObjectHeader.Add(BranchName, JsonArray1);


        // Clear(JsonArray1);
        // JsonObjectHeader.Add(BranchName, JsonArray1)

        // JsonTextWriter.WritePropertyName(BranchName);
        // JsonTextWriter.WriteStartArray;
    end;

    // procedure WriteString(Input: Text)
    // begin
    //     StringWriter.Write(Input);
    // end;


    // procedure AddJsonCurlyBracket(BranchName: Text)
    // begin
    //     JsonTextWriter.WritePropertyName(BranchName);
    //     StringWriter.Write('');
    //     JsonTextWriter.WriteStartObject;
    // end;


    // procedure EndJSonCurlyBracket()
    // begin
    //     JsonTextWriter.WriteEndObject;
    //     StringWriter.Write('');
    // end;


    // procedure AddToJSonValue(Variable: Variant)
    // begin
    //     //JsonTextWriter.WritePropertyName;
    //     JsonTextWriter.WriteValue(FORMAT(Variable, 0, 9));
    // end;


    // procedure AddToJSonValueWithDoubleComm(Variable: Variant)
    // begin
    //     //JsonTextWriter.WritePropertyName;
    //     JsonTextWriter.WriteRawValue(FORMAT(Variable, 0, 9));
    // end;


    procedure AddToJSonRaw(VariableName: Text; Variable: Variant)
    var
        jsonobj1: JsonObject;
    begin
        if Format(Variable) = '' then
            exit;

        if Format(Variable) = 'null' then
            exit;

        if IsBoolean then begin
            if JsonObject1.Contains(VariableName) then
                JsonObject1.Remove(VariableName);
            JsonObject1.Add(VariableName, FORMAT(Variable, 0, 9));
        end else begin
            if JsonObjectHeader.Contains(VariableName) then
                JsonObjectHeader.Remove(VariableName);
            JsonObjectHeader.Add(VariableName, FORMAT(Variable, 0, 9));
        end

        // JsonTextWriter.WritePropertyName(VariableName);
        // JsonTextWriter.WriteRawValue(FORMAT(Variable, 0, 9));
    end;


    procedure CreateWebRequestForGSTNo(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        // ServicePointManager: DotNet ServicePointManager;
        // SecurityProtocolType: DotNet SecurityProtocolType;
        HttpContent: HttpContent;
        ContentHeaders: HttpHeaders;
    begin
        // EwaySetup.GET;

        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method := Method;

        HttpWebRequest.GetHeaders(ContentHeaders);
        ContentHeaders.Add('Content-Type', 'application/json');
        ContentHeaders.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');

        // HttpWebRequest := HttpWebRequest.Create(WebServiceURL);
        // //ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;//TL12  //hk 161225
        // HttpWebRequest.Method := Method;
        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 500000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');
    end;


    procedure UploadJSon3(WebServiceURL: Text; var RequestText: Text; Method: Text)
    var
        // HttpWebRequest: DotNet HttpWebRequest;
        // HttpWebResponse: DotNet WebResponse;

        HttpWebRequest: HttpRequestMessage;
        HttpWebResponse: HttpResponseMessage;
        ResponseText: Text;
        Client: HttpClient;

        Content: HttpContent;
        Headers: HttpHeaders;
    begin

        // HttpWebRequest.SetRequestUri(WebServiceURL);
        // HttpWebRequest.Method := Method;

        // // if Method <> 'GET' then begin    //GET POST
        // Content.WriteFrom(ResponseText);
        // Content.GetHeaders(Headers);
        // Headers.Add('Content-Type', 'application/json');
        // HttpWebRequest.Content := Content;
        // // end;

        // if not Client.Send(HttpWebRequest, HttpWebResponse) then
        //     Error('Web failed.');


        CreateWebRequest(HttpWebRequest, WebServiceURL, Method);
        DoWebRequest(HttpWebRequest, HttpWebResponse, RequestText);
        GetResponseStream(HttpWebResponse, ResponseText);
        RequestText := ResponseText;
    end;
}

