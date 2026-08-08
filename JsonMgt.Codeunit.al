codeunit 50009 "Json Mgt"
{

    trigger OnRun()
    begin
    end;

    var

        JsonObjectHdr: JsonObject;
        JsonArrayHdr: JsonArray;
        JsonArray1: JsonArray;
        JsonObject1: JsonObject;
    //TempPostingExchField: Record 50061;
    // StringBuilder: DotNet StringBuilder;
    // StringWriter: DotNet StringWriter;
    //EwaySetup: Record 50384;

    // JsonTextWriter: DotNet JsonTextWriter;
    // JsonTextReader: DotNet JsonTextReader;

    procedure Initialize()
    var
    //Formatting: DotNet Formatting;
    begin
        Clear(JsonObjectHdr);
        // StringBuilder := StringBuilder.StringBuilder;
        // StringWriter := StringWriter.StringWriter(StringBuilder);
        // JsonTextWriter := JsonTextWriter.JsonTextWriter(StringWriter);
        // JsonTextWriter.Formatting := Formatting.Indented;
    end;


    procedure StartJSon()
    begin

        Initialize();
        // IF ISNULL(StringBuilder) THEN
        //     Initialize;
        // JsonTextWriter.WriteStartObject;
    end;


    procedure StartJSonArray()
    begin

        Clear(JsonArray1);
        // IF ISNULL(StringBuilder) THEN
        //     Initialize;
        // JsonTextWriter.WriteStartArray;
    end;


    procedure AddJSonBranch(BranchName: Text)
    var
        JsonObjectBrnch: JsonObject;
    begin

        Clear(JsonObjectBrnch);
        //JsonObjectBrnch.Add(BranchName, '[');
        JsonObjectHdr.Add(BranchName, JsonArray1);


        // JsonTextWriter.WritePropertyName(BranchName);
        // StringWriter.Write('[');
        // JsonTextWriter.WriteStartObject;
    end;


    procedure AddToJSon(VariableName: Text; Variable: Variant)
    begin

        JsonObject1.Add(VariableName, FORMAT(Variable, 0, 9));

        // JsonTextWriter.WritePropertyName(VariableName);
        // JsonTextWriter.WriteValue(FORMAT(Variable, 0, 9));
    end;


    procedure EndJSonBranch()
    begin

        JsonArray1.Add(JsonObject1);
        Clear(JsonObject1);
        // JsonArrayHeader.Add(JsonObjectHeader);


        // JsonTextWriter.WriteEndObject;
        // StringWriter.Write(']');
    end;


    procedure EndJSonArray()
    begin
        //JsonTextWriter.WriteEndArray;
    end;


    procedure EndJSon()
    begin
        //JsonTextWriter.WriteEndObject;
    end;


    procedure GetJSon() JSon: Text
    var

        Jsontext: Text;
        JsonOutput: OutStream;
        JsonInstr: InStream;
        TempBlob: Codeunit "Temp Blob";
    begin

        Clear(TempBlob);
        TempBlob.CreateOutStream(JsonOutput);
        JsonObjectHdr.WriteTo(JsonOutput);

        TempBlob.CreateInStream(JsonInstr);
        JsonInstr.ReadText(JsonText);

        exit(JsonText);

        // JsonObjectHdr.WriteTo(JSon);
        // exit(JSon);


        // JSon := StringBuilder.ToString;
        // Initialize;
    end;

    //Himanshu 251225
    // procedure ReadJSon(var JsonText: Text; var TempPostingExchField: Record 50385 temporary)
    // var
    //     // PrefixArray: DotNet Array;
    //     // PrefixString: DotNet String;
    //     JsonObject: JsonObject;
    //     JsonArray: JsonArray;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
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
    //     JsonManagement.InitializeObject(JsonText);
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


    //     end;
    //     //if not JsonObject.ReadFrom(JsonText) then 


    //     // PrefixArray := PrefixArray.CreateInstance(GETDOTNETTYPE(String), 1250);
    //     // StringReader := StringReader.StringReader(String); //moved from global to local
    //     // JsonTextReader := JsonTextReader.JsonTextReader(StringReader);
    //     // WHILE JsonTextReader.Read DO
    //     //     CASE TRUE OF
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.StartObject) = 0:
    //     //             ;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.StartArray) = 0:
    //     //             BEGIN
    //     //                 InArray[JsonTextReader.Depth + 1] := TRUE;
    //     //                 ColumnNo := 0;
    //     //             END;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.StartConstructor) = 0:
    //     //             ;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.PropertyName) = 0:
    //     //             BEGIN
    //     //                 PrefixArray.SetValue(JsonTextReader.Value, JsonTextReader.Depth - 1);
    //     //                 IF JsonTextReader.Depth > 1 THEN BEGIN
    //     //                     PrefixString := PrefixString.Join('.', PrefixArray, 0, JsonTextReader.Depth - 1);
    //     //                     IF PrefixString.Length > 0 THEN
    //     //                         PropertyName := PrefixString.ToString + '.' + FORMAT(JsonTextReader.Value, 0, 9)
    //     //                     ELSE
    //     //                         PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //     //                 END ELSE
    //     //                     PropertyName := FORMAT(JsonTextReader.Value, 0, 9);
    //     //             END;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.String) = 0,
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.Integer) = 0,
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.Float) = 0,
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.Boolean) = 0,
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.Date) = 0,
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.Bytes) = 0:
    //     //             BEGIN
    //     //                 //IF NOT TempPostingExchField.GET(JsonTextReader.Depth,JsonTextReader.LineNumber,ColumnNo,PropertyName) THEN BEGIN
    //     //                 TempPostingExchField.INIT;
    //     //                 TempPostingExchField."Data Exch. No." := Depth;
    //     //                 TempPostingExchField."Line No." := LineNumber;
    //     //                 TempPostingExchField."Column No." := ColumnNo;
    //     //                 TempPostingExchField."Node ID" := PropertyName;
    //     //                 TempPostingExchField."Line Position" := LinePosition;
    //     //                 //MESSAGE('PropertyName = %1\\Value = %2',PropertyName,FORMAT(JsonTextReader.Value,0,9));
    //     //                 TempPostingExchField.Value := COPYSTR(FORMAT(JsonTextReader.Value, 0, 9), 1, 250);
    //     //                 TempPostingExchField."Data Exch. Line Def Code" := JsonTextReader.TokenType.ToString;
    //     //                 TempPostingExchField."Entry No." := TempPostingExchField."Entry No." + 1;
    //     //                 TempPostingExchField.INSERT;
    //     //                 //END;
    //     //             END;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.EndConstructor) = 0:
    //     //             ;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.EndArray) = 0:
    //     //             InArray[JsonTextReader.Depth + 1] := FALSE;
    //     //         JsonTextReader.TokenType.CompareTo(JsonToken.EndObject) = 0:
    //     //             IF JsonTextReader.Depth > 0 THEN
    //     //                 IF InArray[JsonTextReader.Depth] THEN ColumnNo += 1;
    //     //     END;
    // end;


    procedure ReadFirstJSonValue(var JsonText: Text; ParameterName: Text) ParameterValue: Text
    var
        PropertyName: Text;

        //JsonToken: DotNet JsonToken;
        JsonToken: JsonToken;
        JsonObjectFirst: JsonObject;
        JsonValue: JsonValue;
    //StringReader: DotNet StringReader;
    begin
        Clear(JsonToken);

        if not JsonObjectFirst.ReadFrom(JsonText) then
            Error('Invalid JSON');

        if JsonObjectFirst.Get(ParameterName, JsonToken) then begin
            if JsonToken.IsValue() then begin
                JsonValue := JsonToken.AsValue();
                exit(JsonValue.AsText());
            end;
        end;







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

    // WebClient: DotNet WebClient;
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
        // EwaySetup.GET;

        HttpWebRequest.SetRequestUri(WebServiceURL);
        HttpWebRequest.Method(Method);

        HttpWebRequest.GetHeaders(Headers);
        Headers.Add('Accept', 'application/json');
        Headers.Add('Content-Type', 'application/json');

        // Headers.Add('x-auth-token', EwaySetup.Password1 + EwaySetup.Password2);
        // Headers.Add('companyid', EwaySetup."Company ID");



        // HttpWebRequest := HttpWebRequest.Create(WebServiceURL);
        // //ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls;
        // //ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls11;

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


    // procedure SetRequestStream(var HttpWebRequest: HttpRequestMessage; var String: Text)
    // var
    //     StreamWriter: DotNet StreamWriter;
    //     Encoding: DotNet Encoding;
    // begin
    //     StreamWriter := StreamWriter.StreamWriter(HttpWebRequest.GetRequestStream, Encoding.GetEncoding('iso8859-1'));
    //     StreamWriter.Write(String);
    //     StreamWriter.Close;
    // end;


    // procedure DoWebRequest(var HttpWebRequest:HttpRequestMessage; var HttpWebResponse:HttpResponseMessage; IgnoreCode: Code[10])
    // var
    //     NAVWebRequest: DotNet NAVWebRequest;
    //     HttpWebException: DotNet WebException;
    //     HttpWebRequestError: Label 'Error: %1\%2';
    // begin
    //     NAVWebRequest := NAVWebRequest.NAVWebRequest;
    //     IF NOT NAVWebRequest.doRequest(HttpWebRequest, HttpWebException, HttpWebResponse) THEN
    //         IF (IgnoreCode = '') OR (STRPOS(HttpWebException.Message, IgnoreCode) = 0) THEN
    //             ERROR(HttpWebRequestError, HttpWebException.Status.ToString, HttpWebException.Message);
    // end;


    // procedure GetResponseStream(var HttpWebResponse: HttpResponseMessage; var String: Text)
    // var
    //     StreamReader: DotNet StreamReader;
    //     MemoryStream: DotNet MemoryStream;
    // begin
    //     StreamReader := StreamReader.StreamReader(HttpWebResponse.GetResponseStream);
    //     String := StreamReader.ReadToEnd;
    // end;

    //Himanshu 251225

    // procedure GetValueFromJsonString(var String: Text; ParameterName: Text): Text
    // var
    //     TempPostingExchField: Record 50385;
    // begin
    //     ReadJSon(String, TempPostingExchField);
    //     EXIT(GetJsonValue(TempPostingExchField, ParameterName));
    // end;

    //Himanshu 251225
    // procedure GetJsonValue(var TempPostingExchField: Record 50385 temporary; ParameterName: Text): Text
    // begin
    //     WITH TempPostingExchField DO BEGIN
    //         SETRANGE("Node ID", ParameterName);
    //         IF FINDFIRST THEN EXIT(Value);
    //     END;
    // end;

    //himanshu++ 221225
    // procedure AddDecToJSon(VariableName: Text; Variable: JsonValue)
    // var
    //     Jsonobj: JsonObject;
    // begin

    //     Jsonobj.Add(VariableName, Variable);
    //     JsonObjectHdr.Add('AddDecToJSon', Jsonobj);
    //     // JsonTextWriter.WritePropertyName(VariableName);
    //     // JsonTextWriter.WriteValue(Variable);
    // end;


    // procedure AddNullToJSon(VariableName: Text)
    // var
    //     Jsonobj: JsonObject;
    // begin
    //     Clear(Jsonobj);
    //     Jsonobj.Add(VariableName, 'null');
    //     JsonObjectHdr.Add('AddNullToJSon', Jsonobj);

    //     // JsonTextWriter.WritePropertyName(VariableName);
    //     // JsonTextWriter.WriteRawValue('null');
    // end;


    // procedure CreateWebRequest2(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    // begin
    //     EwaySetup.GET;
    //     HttpWebRequest := HttpWebRequest.Create(WebServiceURL);
    //     HttpWebRequest.Method := Method;
    //     HttpWebRequest.KeepAlive := TRUE;
    //     HttpWebRequest.Timeout := 30000;
    //     //HttpWebRequest.Accept('application/json');
    //     //HttpWebRequest.Accept('application/json');
    //     HttpWebRequest.ContentType('application/json');
    //     //HttpWebRequest.Headers.Add('content-type:application/json');
    //     //HttpWebRequest.Headers.Add(EwaySetup."Admin Token Type"+EwaySetup."Admin Personal Token");
    // end;


    // procedure UploadJSon2(WebServiceURL: Text; var String: Text; Method: Text)
    // var
    //     HttpWebRequest: DotNet HttpWebRequest;
    //     HttpWebResponse: DotNet WebResponse;
    // begin
    //     CreateWebRequest2(HttpWebRequest, WebServiceURL, Method);
    //     SetRequestStream(HttpWebRequest, String);
    //     DoWebRequest(HttpWebRequest, HttpWebResponse, '');
    //     GetResponseStream(HttpWebResponse, String);
    // end;


    // procedure UploadJSon(WebServiceURL: Text; var String: Text; Method: Text)
    // var
    //     HttpWebRequest: DotNet HttpWebRequest;
    //     HttpWebResponse: DotNet WebResponse;
    // begin
    //     CreateWebRequest(HttpWebRequest, WebServiceURL, Method);
    //     SetRequestStream(HttpWebRequest, String);
    //     DoWebRequest(HttpWebRequest, HttpWebResponse, '');
    //     GetResponseStream(HttpWebResponse, String);
    // end;


    // procedure ReadJSon2(var String: DotNet String; var TempPostingExchField: Record "50385" temporary)
    // var
    //     PrefixArray: DotNet Array;
    //     PrefixString: DotNet String;
    //     PropertyName: Text;
    //     ColumnNo: Integer;
    //     InArray: array[250] of Boolean;
    //     JsonToken: DotNet JsonToken;
    //     StringReader: DotNet StringReader;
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


    // procedure StartJsonArray2(BranchName: Text)
    // begin
    //     JsonTextWriter.WritePropertyName(BranchName);
    //     JsonTextWriter.WriteStartArray;
    // end;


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


    // procedure AddToJSonRaw(VariableName: Text; Variable: Variant)
    // begin
    //     JsonTextWriter.WritePropertyName(VariableName);
    //     JsonTextWriter.WriteRawValue(FORMAT(Variable, 0, 9));
    // end;

    //himanshu-- 221225
    procedure CreateWebRequestForGSTNo(var HttpWebRequest: HttpRequestMessage; WebServiceURL: Text; Method: Text)
    var
        ContentHeaders: HttpHeaders;
    // ServicePointManager: DotNet ServicePointManager;
    // SecurityProtocolType: DotNet SecurityProtocolType;
    begin
        // EwaySetup.GET;
        HttpWebRequest.SetRequestUri(WebServiceURL);

        HttpWebRequest.GetHeaders(ContentHeaders);

        HttpWebRequest.Method := Method;
        ContentHeaders.Add('Content-Type', 'application/json');
        ContentHeaders.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');
        //ServicePointManager.SecurityProtocol := SecurityProtocolType.Tls12;//TL12
        // HttpWebRequest.KeepAlive := TRUE;
        // HttpWebRequest.Timeout := 500000;
        // HttpWebRequest.ContentType('application/json');
        // HttpWebRequest.Headers.Add('apikey', 'eccdfa79-adba-40ac-b9eb-e8fa2e678fc5');
    end;
}

