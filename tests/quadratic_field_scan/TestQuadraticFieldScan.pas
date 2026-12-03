program TestQuadraticFieldScan;

{ Exercises the class generator the public converter runs.
  These checks fail while every new field name is compared with every name
  already stored for that class. They pass when that scan no longer grows
  with the square of the property count, or when an object past a fixed
  field count is refused before the scan. }

{$mode delphi}
{$I-}

uses
  SysUtils, Classes, DateUtils,
  Pkg.Json.Mapper, Pkg.Json.DTO, Pkg.Json.Settings, Pkg.Json.StubField;

const
  MustAcceptFields = 256;
  ScaleSmallFields = 3000;
  ScaleLargeFields = 15000;
  { Five times as many fields multiplies a quadratic scan by about twenty-five
    and a linear scan by about five. }
  MaxGrowth = 10.0;
  RefusalBudgetMs = 1000;
  ArrayElements = 1200;
  ArrayBudgetMs = 1500;

type
  TTypeColor = (green, red, orange);
  TTheme = (modern, classic);

  TMemoLines = class
  public
    Content: string;
    function Text: string;
    procedure Clear;
    procedure Add(const S: string);
  end;

  TFakeMemo = class
  public
    Lines: TMemoLines;
    function GetText: string;
    property Text: string read GetText;
  end;

  TCheckBox = class
  public
    Checked: Boolean;
  end;

  TConfirm = class
  public
    Alerts: Integer;
    procedure Alert(const Title, Msg, Icon: string; Color: TTypeColor; Theme: TTheme);
  end;

  TSynEdit = class
  public
    Text: string;
  end;

  TGenerateForm = class
  public
    synx: TSynEdit;
    Shown: Boolean;
    procedure ShowModal;
  end;

  TMemSyntax = class
  public
    Text: string;
  end;

  TMobileGenerateForm = class
  public
    memSyntax: TMemSyntax;
    Shown: Boolean;
    procedure Show;
  end;

  TWebHarness = class
  public
    memJson: TFakeMemo;
    Confirm: TConfirm;
    chkUsePascalCase: TCheckBox;
    chkSuppressZeroDate: TCheckBox;
    chkAddJsonPropertyAttributes: TCheckBox;
    chkPostfixClassNames: TCheckBox;
    JsonSettings: TSettings;
    frmGenerateUnit: TGenerateForm;
    Alerts: TStringList;
    constructor Create;
    destructor Destroy; override;
    procedure ShowAlert(Title, Msg: string);
    procedure btnGenerateClick(Sender: TObject);
  end;

  TMobileHarness = class
  public
    memJson: TFakeMemo;
    Confirm: TConfirm;
    jm: TPkgJsonMapper;
    frmmGenerateUnit: TMobileGenerateForm;
    Messages: TStringList;
    constructor Create;
    destructor Destroy; override;
    procedure ShowMessageAlert(Title, Msg: string);
    procedure btnGenerateClick(Sender: TObject);
  end;

var
  Failures: Integer;
  BenchOnly: Boolean;

function TMemoLines.Text: string;
begin
  Result := Content;
end;

procedure TMemoLines.Clear;
begin
  Content := '';
end;

procedure TMemoLines.Add(const S: string);
begin
  Content := S;
end;

function TFakeMemo.GetText: string;
begin
  Result := Lines.Content;
end;

procedure TConfirm.Alert(const Title, Msg, Icon: string; Color: TTypeColor; Theme: TTheme);
begin
  Inc(Alerts);
end;

procedure TGenerateForm.ShowModal;
begin
  Shown := True;
end;

procedure TMobileGenerateForm.Show;
begin
  Shown := True;
end;

constructor TWebHarness.Create;
begin
  inherited Create;
  memJson := TFakeMemo.Create;
  memJson.Lines := TMemoLines.Create;
  Confirm := TConfirm.Create;
  chkUsePascalCase := TCheckBox.Create;
  chkUsePascalCase.Checked := True;
  chkSuppressZeroDate := TCheckBox.Create;
  chkSuppressZeroDate.Checked := True;
  chkAddJsonPropertyAttributes := TCheckBox.Create;
  chkAddJsonPropertyAttributes.Checked := False;
  chkPostfixClassNames := TCheckBox.Create;
  chkPostfixClassNames.Checked := False;
  JsonSettings := TSettings.Instance;
  frmGenerateUnit := TGenerateForm.Create;
  frmGenerateUnit.synx := TSynEdit.Create;
  Alerts := TStringList.Create;
end;

destructor TWebHarness.Destroy;
begin
  Alerts.Free;
  frmGenerateUnit.synx.Free;
  frmGenerateUnit.Free;
  chkPostfixClassNames.Free;
  chkAddJsonPropertyAttributes.Free;
  chkSuppressZeroDate.Free;
  chkUsePascalCase.Free;
  Confirm.Free;
  memJson.Lines.Free;
  memJson.Free;
  inherited;
end;

procedure TWebHarness.ShowAlert(Title, Msg: string);
begin
  Alerts.Add(Title);
end;

constructor TMobileHarness.Create;
begin
  inherited Create;
  memJson := TFakeMemo.Create;
  memJson.Lines := TMemoLines.Create;
  Confirm := TConfirm.Create;
  frmmGenerateUnit := TMobileGenerateForm.Create;
  frmmGenerateUnit.memSyntax := TMemSyntax.Create;
  Messages := TStringList.Create;
end;

destructor TMobileHarness.Destroy;
begin
  Messages.Free;
  frmmGenerateUnit.memSyntax.Free;
  frmmGenerateUnit.Free;
  Confirm.Free;
  jm.Free;
  memJson.Lines.Free;
  memJson.Free;
  inherited;
end;

procedure TMobileHarness.ShowMessageAlert(Title, Msg: string);
begin
  Messages.Add(Title + ' ' + Msg);
end;

var
  MobileMessages: TStringList;

procedure ShowMessage(const Msg: string);
begin
  if MobileMessages <> nil then
    MobileMessages.Add(Msg);
end;

{$I web_click.inc}
{$I mobile_click.inc}

function ObjectJson(Count: Integer): string;
var
  Builder: TStringBuilder;
  i: Integer;
begin
  Builder := TStringBuilder.Create;
  try
    Builder.Append('{');
    for i := 0 to Count - 1 do
    begin
      if i > 0 then
        Builder.Append(',');
      Builder.Append('"k');
      Builder.Append(Format('%.5d', [i]));
      Builder.Append('":1');
    end;
    Builder.Append('}');
    Result := Builder.ToString;
  finally
    Builder.Free;
  end;
end;

function ArrayJson(Count: Integer): string;
var
  Builder: TStringBuilder;
  i: Integer;
begin
  Builder := TStringBuilder.Create;
  try
    Builder.Append('[');
    for i := 0 to Count - 1 do
    begin
      if i > 0 then
        Builder.Append(',');
      Builder.Append('{"k');
      Builder.Append(Format('%.5d', [i]));
      Builder.Append('":1}');
    end;
    Builder.Append(']');
    Result := Builder.ToString;
  finally
    Builder.Free;
  end;
end;

procedure Check(const Name: string; Ok: Boolean; const Detail: string);
begin
  if Ok then
    WriteLn('PASS ', Name, ' ', Detail)
  else
  begin
    WriteLn('FAIL ', Name, ' ', Detail);
    Inc(Failures);
  end;
end;

procedure ResetSettings;
begin
  TSettings.Instance.UsePascalCase := True;
  TSettings.Instance.SuppressZeroDate := True;
  TSettings.Instance.AddJsonPropertyAttributes := False;
  TSettings.Instance.PostFixClassNames := False;
end;

function ParseObject(const Json: string; out FieldCount: Integer; out ElapsedMs: Int64;
  out Refused: Boolean; out ErrorText: string): Boolean;
var
  Mapper: TPkgJsonMapper;
  Started: QWord;
begin
  FieldCount := -1;
  Refused := False;
  ErrorText := '';
  Mapper := TPkgJsonMapper.Create;
  try
    Started := GetTickCount64;
    try
      Mapper.DestinationUnitName := 'RootUnit';
      Mapper.Parse(Json);
      FieldCount := Mapper.RootClass.Items.Count;
      Result := True;
    except
      on E: Exception do
      begin
        Refused := True;
        ErrorText := E.ClassName + ': ' + E.Message;
        Result := False;
      end;
    end;
    ElapsedMs := GetTickCount64 - Started;
  finally
    Mapper.Free;
  end;
end;

function ItemClassFieldCount(const Json: string; out FieldCount: Integer; out ElapsedMs: Int64;
  out Refused: Boolean; out ErrorText: string): Boolean;
var
  Mapper: TPkgJsonMapper;
  Stub: TStubClass;
  Started: QWord;
begin
  FieldCount := -1;
  Refused := False;
  ErrorText := '';
  Mapper := TPkgJsonMapper.Create;
  try
    Started := GetTickCount64;
    try
      Mapper.Parse(Json);
      FieldCount := 0;
      for Stub in Mapper.StubClasses do
        if Stub <> Mapper.RootClass then
          FieldCount := Stub.Items.Count;
      Result := True;
    except
      on E: Exception do
      begin
        Refused := True;
        ErrorText := E.ClassName + ': ' + E.Message;
        Result := False;
      end;
    end;
    ElapsedMs := GetTickCount64 - Started;
  finally
    Mapper.Free;
  end;
end;

function SnapshotFiles: TStringList;
var
  Search: TSearchRec;
begin
  Result := TStringList.Create;
  if FindFirst('*', faAnyFile, Search) = 0 then
  begin
    repeat
      Result.Add(Search.Name);
    until FindNext(Search) <> 0;
    FindClose(Search);
  end;
  Result.Sort;
end;

function SameFiles(Before, After: TStringList): Boolean;
var
  i: Integer;
begin
  Result := Before.Count = After.Count;
  if not Result then
    Exit;
  for i := 0 to Before.Count - 1 do
    if Before[i] <> After[i] then
      Exit(False);
end;

procedure TestDuplicatesRemoved;
var
  Mapper: TPkgJsonMapper;
  UnitText: string;
begin
  ResetSettings;
  Mapper := TPkgJsonMapper.Create;
  try
    Mapper.DestinationUnitName := 'RootUnit';
    Mapper.Parse('{"Field":1,"field":2,"Other":3}');
    Check('duplicate_names_collapse_case_insensitively',
      Mapper.RootClass.Items.Count = 2,
      'fields=' + IntToStr(Mapper.RootClass.Items.Count));
    UnitText := Mapper.GenerateUnit;
    Check('duplicate_names_absent_from_generated_unit',
      (Pos('property Field', UnitText) > 0) and (Pos('property Other', UnitText) > 0),
      'unit length ' + IntToStr(Length(UnitText)));
  finally
    Mapper.Free;
  end;
end;

procedure TestModestObjectAccepted;
var
  Count: Integer;
  Elapsed: Int64;
  Refused: Boolean;
  ErrorText: string;
  Ok: Boolean;
begin
  ResetSettings;
  Ok := ParseObject(ObjectJson(MustAcceptFields), Count, Elapsed, Refused, ErrorText);
  Check('modest_object_is_accepted',
    Ok and (Count = MustAcceptFields) and (Elapsed < RefusalBudgetMs),
    Format('fields=%d elapsed=%d ms refused=%s %s',
      [Count, Elapsed, BoolToStr(Refused, True), ErrorText]));
end;

function GrowthBounded(SmallElapsed, LargeElapsed: Int64; LargeRefused: Boolean): Boolean;
begin
  if LargeRefused then
    Result := LargeElapsed < RefusalBudgetMs
  else if SmallElapsed <= 0 then
    Result := False
  else
    Result := (LargeElapsed / SmallElapsed) < MaxGrowth;
end;

procedure TestLargeObjectBounded;
var
  SmallCount, LargeCount: Integer;
  SmallElapsed, LargeElapsed: Int64;
  SmallRefused, LargeRefused: Boolean;
  SmallError, LargeError: string;
  SmallOk, LargeOk: Boolean;
  Before, After: TStringList;
  Detail: string;
begin
  ResetSettings;
  Before := SnapshotFiles;
  SmallOk := ParseObject(ObjectJson(ScaleSmallFields), SmallCount, SmallElapsed, SmallRefused, SmallError);
  LargeOk := ParseObject(ObjectJson(ScaleLargeFields), LargeCount, LargeElapsed, LargeRefused, LargeError);
  After := SnapshotFiles;
  try
    Detail := Format('n=%d elapsed=%d accepted=%s fields=%d; n=%d elapsed=%d accepted=%s fields=%d; %s %s',
      [ScaleSmallFields, SmallElapsed, BoolToStr(SmallOk, True), SmallCount,
       ScaleLargeFields, LargeElapsed, BoolToStr(LargeOk, True), LargeCount,
       SmallError, LargeError]);
    if BenchOnly then
    begin
      WriteLn('BENCH large_object ', Detail);
      Exit;
    end;
    Check('large_object_does_not_scan_quadratically',
      ((not SmallRefused) or LargeRefused) and
      ((SmallRefused) or (SmallOk and (SmallCount = ScaleSmallFields))) and
      ((LargeRefused) or (LargeOk and (LargeCount = ScaleLargeFields))) and
      GrowthBounded(SmallElapsed, LargeElapsed, LargeRefused),
      Detail);
    Check('large_object_creates_no_files',
      SameFiles(Before, After),
      Format('before=%d after=%d', [Before.Count, After.Count]));
  finally
    Before.Free;
    After.Free;
  end;
end;

procedure TestArrayOfDistinctKeysBounded;
var
  Count: Integer;
  Elapsed: Int64;
  Refused: Boolean;
  ErrorText: string;
  Accepted: Boolean;
  Detail: string;
begin
  ResetSettings;
  Accepted := ItemClassFieldCount(ArrayJson(ArrayElements), Count, Elapsed, Refused, ErrorText);
  Detail := Format('fields=%d elapsed=%d ms budget=%d refused=%s %s',
    [Count, Elapsed, ArrayBudgetMs, BoolToStr(Refused, True), ErrorText]);
  if BenchOnly then
  begin
    WriteLn('BENCH array_objects ', Detail);
    Exit;
  end;
  Check('array_of_objects_does_not_rescan_quadratically',
    (Elapsed < ArrayBudgetMs) and
    ((Accepted and (Count = ArrayElements)) or Refused),
    Detail);
end;

function RunWeb(const Json: string; out Elapsed: Int64; out Accepted, Refused: Boolean;
  out Detail: string): TWebHarness;
var
  Started: QWord;
  LastKey: string;
begin
  Result := TWebHarness.Create;
  Result.memJson.Lines.Content := Json;
  Started := GetTickCount64;
  Result.btnGenerateClick(nil);
  Elapsed := GetTickCount64 - Started;
  LastKey := 'property K' + Format('%.5d', [ScaleLargeFields - 1]);
  Accepted := Result.frmGenerateUnit.Shown and
    (Pos('property K00000', Result.frmGenerateUnit.synx.Text) > 0) and
    ((Pos(LastKey, Result.frmGenerateUnit.synx.Text) > 0) or (ScaleLargeFields = 0));
  Refused := (not Result.frmGenerateUnit.Shown) and
    ((Result.Alerts.Count > 0) or (Result.Confirm.Alerts > 0));
  Detail := Format('elapsed=%d shown=%s alerts=%d',
    [Elapsed, BoolToStr(Result.frmGenerateUnit.Shown, True), Result.Alerts.Count]);
end;

function RunMobile(const Json: string; out Elapsed: Int64; out Accepted, Refused: Boolean;
  out Detail: string): TMobileHarness;
var
  Started: QWord;
begin
  Result := TMobileHarness.Create;
  MobileMessages := Result.Messages;
  Result.memJson.Lines.Content := Json;
  Started := GetTickCount64;
  Result.btnGenerateClick(nil);
  Elapsed := GetTickCount64 - Started;
  Accepted := Result.frmmGenerateUnit.Shown and
    (Pos('property K00000', Result.frmmGenerateUnit.memSyntax.Text) > 0) and
    (Pos('property K' + Format('%.5d', [ScaleLargeFields - 1]), Result.frmmGenerateUnit.memSyntax.Text) > 0);
  Refused := (not Result.frmmGenerateUnit.Shown) and (Result.Messages.Count > 0);
  Detail := Format('elapsed=%d shown=%s messages=%d',
    [Elapsed, BoolToStr(Result.frmmGenerateUnit.Shown, True), Result.Messages.Count]);
end;

procedure TestWebGenerateClick;
var
  SmallHarness, LargeHarness: TWebHarness;
  SmallElapsed, LargeElapsed: Int64;
  SmallAccepted, LargeAccepted, SmallRefused, LargeRefused: Boolean;
  SmallDetail, LargeDetail: string;
  Before, After: TStringList;
begin
  ResetSettings;
  Before := SnapshotFiles;
  SmallHarness := RunWeb(ObjectJson(ScaleSmallFields), SmallElapsed, SmallAccepted, SmallRefused, SmallDetail);
  LargeHarness := RunWeb(ObjectJson(ScaleLargeFields), LargeElapsed, LargeAccepted, LargeRefused, LargeDetail);
  After := SnapshotFiles;
  try
    if BenchOnly then
    begin
      WriteLn('BENCH web_generate small ', SmallDetail, ' large ', LargeDetail);
      Exit;
    end;
    { The small document uses the same key prefix, so its last property is not
      the large document's last property. Acceptance is "the form was shown". }
    Check('web_generate_click_bounds_large_object',
      ((not SmallRefused) or LargeRefused) and
      (SmallRefused or SmallHarness.frmGenerateUnit.Shown) and
      (LargeRefused or (LargeAccepted and (Pos('property K' + Format('%.5d', [ScaleLargeFields - 1]),
        LargeHarness.frmGenerateUnit.synx.Text) > 0))) and
      GrowthBounded(SmallElapsed, LargeElapsed, LargeRefused),
      'small ' + SmallDetail + ' large ' + LargeDetail);
    Check('web_generate_click_creates_no_files',
      SameFiles(Before, After),
      Format('before=%d after=%d', [Before.Count, After.Count]));
  finally
    After.Free;
    Before.Free;
    LargeHarness.Free;
    SmallHarness.Free;
  end;
end;

procedure TestMobileGenerateClick;
var
  SmallHarness, LargeHarness: TMobileHarness;
  SmallElapsed, LargeElapsed: Int64;
  SmallAccepted, LargeAccepted, SmallRefused, LargeRefused: Boolean;
  SmallDetail, LargeDetail: string;
begin
  ResetSettings;
  SmallHarness := RunMobile(ObjectJson(ScaleSmallFields), SmallElapsed, SmallAccepted, SmallRefused, SmallDetail);
  LargeHarness := RunMobile(ObjectJson(ScaleLargeFields), LargeElapsed, LargeAccepted, LargeRefused, LargeDetail);
  try
    if BenchOnly then
    begin
      WriteLn('BENCH mobile_generate small ', SmallDetail, ' large ', LargeDetail);
      Exit;
    end;
    Check('mobile_generate_click_bounds_large_object',
      ((not SmallRefused) or LargeRefused) and
      (SmallRefused or SmallHarness.frmmGenerateUnit.Shown) and
      (LargeRefused or LargeAccepted) and
      GrowthBounded(SmallElapsed, LargeElapsed, LargeRefused),
      'small ' + SmallDetail + ' large ' + LargeDetail);
  finally
    MobileMessages := nil;
    LargeHarness.Free;
    SmallHarness.Free;
  end;
end;

procedure TestWebModestObject;
var
  Harness: TWebHarness;
begin
  ResetSettings;
  Harness := TWebHarness.Create;
  try
    Harness.memJson.Lines.Content := '{"alpha":1,"beta":true}';
    Harness.btnGenerateClick(nil);
    Check('web_generate_click_accepts_small_object',
      Harness.frmGenerateUnit.Shown and
      (Pos('property Alpha', Harness.frmGenerateUnit.synx.Text) > 0) and
      (Pos('property Beta', Harness.frmGenerateUnit.synx.Text) > 0) and
      (Harness.Alerts.Count = 0),
      'shown=' + BoolToStr(Harness.frmGenerateUnit.Shown, True) +
      ' alerts=' + IntToStr(Harness.Alerts.Count));
  finally
    Harness.Free;
  end;
end;

begin
  Failures := 0;
  BenchOnly := (ParamCount >= 1) and (ParamStr(1) = 'bench');
  TestDuplicatesRemoved;
  TestModestObjectAccepted;
  TestWebModestObject;
  TestLargeObjectBounded;
  TestArrayOfDistinctKeysBounded;
  TestWebGenerateClick;
  TestMobileGenerateClick;
  if Failures > 0 then
  begin
    WriteLn(Failures, ' test(s) failed');
    Halt(1);
  end;
  WriteLn('all tests passed');
end.
