unit Rest.JsonReflect;

{ Test shim for the attribute types declared by Pkg.Json.DTO. }

interface

type
  TConverterType = (ctObjects, ctStrings, ctString, ctTypeObjects, ctJSON, ctBytes);
  TReverterType = (rtObjects, rtStrings, rtString, rtTypeObjects, rtJSON, rtBytes);
  TListOfObjects = array of TObject;

  TJSONInterceptor = class
  public
    function ObjectsConverter(Data: TObject; Field: string): TListOfObjects; virtual;
    function StringConverter(Data: TObject; Field: string): string; virtual;
    procedure StringReverter(Data: TObject; Field: string; Arg: string); virtual;
  end;

  JsonReflectAttribute = class(TCustomAttribute)
  public
    constructor Create(AConverterType: TConverterType; AReverterType: TReverterType;
      AInterceptor: TClass = nil; APopulationCustomizer: TClass = nil;
      AConverterEvent: Boolean = False);
  end;

implementation

constructor JsonReflectAttribute.Create(AConverterType: TConverterType; AReverterType: TReverterType;
  AInterceptor: TClass; APopulationCustomizer: TClass; AConverterEvent: Boolean);
begin
  inherited Create;
end;

function TJSONInterceptor.ObjectsConverter(Data: TObject; Field: string): TListOfObjects;
begin
  Result := nil;
end;

function TJSONInterceptor.StringConverter(Data: TObject; Field: string): string;
begin
  Result := '';
end;

procedure TJSONInterceptor.StringReverter(Data: TObject; Field: string; Arg: string);
begin
end;

end.
