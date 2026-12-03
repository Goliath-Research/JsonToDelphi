unit Rest.Json;

{ Test shim for the REST.Json symbols Pkg.Json.DTO references.
  Parsing and field-name scanning do not serialize DTO instances. }

interface

uses
  SysUtils, System.Json;

type
  TJsonOption = (joDateIsUTC, joDateFormatISO8601, joIgnoreEmptyStrings, joIgnoreEmptyArrays);
  TJsonOptions = set of TJsonOption;

  EConversionError = class(Exception);

  TJson = class
  public
    class function ObjectToJsonString(AObject: TObject; Options: TJsonOptions): string;
    class procedure JsonToObject(AObject: TObject; JSONObject: TJSONObject; Options: TJsonOptions);
  end;

  TJSONUnMarshal = class
  public
    procedure SetFieldArray(AObject: TObject; const Field: string; Arr: TJSONArray);
  end;

const
  SCannotCreateObject = 'Cannot create object';

implementation

class function TJson.ObjectToJsonString(AObject: TObject; Options: TJsonOptions): string;
begin
  Result := '{}';
end;

class procedure TJson.JsonToObject(AObject: TObject; JSONObject: TJSONObject; Options: TJsonOptions);
begin
end;

procedure TJSONUnMarshal.SetFieldArray(AObject: TObject; const Field: string; Arr: TJSONArray);
begin
end;

end.
