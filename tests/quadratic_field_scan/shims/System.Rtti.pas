unit System.Rtti;

{ Test shim for the RTTI surface Pkg.Json.DTO mentions.
  Class generation of plain fields does not call these methods. }

interface

type
  TValue = record
    function AsObject: TObject;
    function AsType<T>: T;
  end;

  TRttiMember = class
    function GetValue(Instance: TObject): TValue; virtual;
  end;

  TRttiProperty = class(TRttiMember)
  end;

  TRttiField = class(TRttiMember)
    procedure SetValue(Instance: TObject; const AValue: TValue); overload;
    procedure SetValue(Instance: TObject; const AValue: Double); overload;
  end;

  TRttiType = class
    function GetProperty(const AName: string): TRttiProperty;
    function GetField(const AName: string): TRttiField;
  end;

  TRttiContext = record
    function GetType(AClass: TClass): TRttiType; overload;
    function GetType(ATypeInfo: Pointer): TRttiType; overload;
  end;

implementation

function TValue.AsObject: TObject;
begin
  Result := nil;
end;

function TValue.AsType<T>: T;
begin
  Result := Default(T);
end;

function TRttiMember.GetValue(Instance: TObject): TValue;
begin
  Result := Default(TValue);
end;

procedure TRttiField.SetValue(Instance: TObject; const AValue: TValue);
begin
end;

procedure TRttiField.SetValue(Instance: TObject; const AValue: Double);
begin
end;

function TRttiType.GetProperty(const AName: string): TRttiProperty;
begin
  Result := nil;
end;

function TRttiType.GetField(const AName: string): TRttiField;
begin
  Result := nil;
end;

function TRttiContext.GetType(AClass: TClass): TRttiType;
begin
  Result := nil;
end;

function TRttiContext.GetType(ATypeInfo: Pointer): TRttiType;
begin
  Result := nil;
end;

end.
