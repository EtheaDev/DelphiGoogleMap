{******************************************************************************}
{                                                                              }
{       Delphi Google Map Viewer                                               }
{                                                                              }
{       Copyright (c) 2021-2026 (Ethea S.r.l.)                                 }
{       Author: Carlo Barazzetta                                               }
{       Contributors:                                                          }
{         littleearth (https://github.com/littleearth)                         }
{         tbegsr (https://github.com/tbegsr)                                   }
{                                                                              }
{       https://github.com/EtheaDev/DelphiGoogleMap                            }
{                                                                              }
{******************************************************************************}
{                                                                              }
{  Licensed under the Apache License, Version 2.0 (the "License");             }
{  you may not use this file except in compliance with the License.            }
{  You may obtain a copy of the License at                                     }
{                                                                              }
{      http://www.apache.org/licenses/LICENSE-2.0                              }
{                                                                              }
{  Unless required by applicable law or agreed to in writing, software         }
{  distributed under the License is distributed on an "AS IS" BASIS,           }
{  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.    }
{  See the License for the specific language governing permissions and         }
{  limitations under the License.                                              }
{                                                                              }
{******************************************************************************}

/// <summary>
///  "Test Google Map..." of the component editor: a working map, with the settings of the
///  component on the form, inside the IDE.
///
///  Three things make a design-time run different from a runtime one, and all
///  three are handled here, not in the component:
///  - WebView2Loader.dll sits next to the application, never next to bds.exe:
///    it is loaded by full path before the browser is created (Vcl.Edge then
///    asks Windows for "WebView2Loader.dll" and gets the module already loaded);
///  - the user data folder of WebView2 would be created next to bds.exe (not
///    writable): a folder of the user is registered instead;
///  - the component on the form is in csDesigning and never shows the map:
///    what runs is a copy of it (Assign), owned by the test form. The component
///    being designed is never changed.
/// </summary>
unit Vcl.GoogleMapTestForm;

interface

uses
  Winapi.Windows
  , Winapi.Messages
  , System.SysUtils
  , System.Classes
  , Vcl.Graphics
  , Vcl.Controls
  , Vcl.Forms
  , Vcl.StdCtrls
  , Vcl.ExtCtrls
  , Vcl.ComCtrls
  , Vcl.GoogleMap
  ;

const
  WM_SHOW_TEST_MAP = WM_USER + 1;

type
  TEdgeGoogleMapTestForm = class(TForm)
    PanelHeader: TPanel;
    gbMap: TGroupBox;
    lbMapType: TLabel;
    cbMapType: TComboBox;
    lbColorScheme: TLabel;
    cbColorScheme: TComboBox;
    lbZoom: TLabel;
    edZoom: TEdit;
    udZoom: TUpDown;
    chkTraffic: TCheckBox;
    chkBicycling: TCheckBox;
    chkStreetView: TCheckBox;
    chkFullScreen: TCheckBox;
    chkZoomControl: TCheckBox;
    chkTypeControl: TCheckBox;
    gbNavigation: TGroupBox;
    lbAddress: TLabel;
    edAddress: TEdit;
    btnGotoAddress: TButton;
    lbLatitude: TLabel;
    edLatitude: TEdit;
    lbLongitude: TLabel;
    edLongitude: TEdit;
    btnGotoLocation: TButton;
    lbClickHint: TLabel;
    gbRouting: TGroupBox;
    lbStart: TLabel;
    edStart: TEdit;
    lbDestination: TLabel;
    edDestination: TEdit;
    lbMode: TLabel;
    cbRouteMode: TComboBox;
    chkDirectionsPanel: TCheckBox;
    lbWaypoints: TLabel;
    memoWaypoints: TMemo;
    chkOptimize: TCheckBox;
    btnRoute: TButton;
    gbRandom: TGroupBox;
    lbCount: TLabel;
    edCount: TEdit;
    udCount: TUpDown;
    lbRadius: TLabel;
    edRadius: TEdit;
    udRadius: TUpDown;
    lbRandomHint: TLabel;
    btnRandomPoints: TButton;
    btnRandomRoute: TButton;
    btnClear: TButton;
    PanelMap: TPanel;
    PanelFooter: TPanel;
    memoLog: TMemo;
    btnClose: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure cbMapTypeChange(Sender: TObject);
    procedure cbColorSchemeChange(Sender: TObject);
    procedure edZoomChange(Sender: TObject);
    procedure LayerCheckClick(Sender: TObject);
    procedure btnGotoAddressClick(Sender: TObject);
    procedure btnGotoLocationClick(Sender: TObject);
    procedure btnRouteClick(Sender: TObject);
    procedure btnRandomPointsClick(Sender: TObject);
    procedure btnRandomRouteClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
  private
    FViewer: TEdgeGoogleMapViewer;
    FUpdating: Boolean;
    FRandomCenter: TLatLng;
    FRandomPoints: TArray<TLatLng>;
    procedure WMShowTestMap(var Message: TMessage); message WM_SHOW_TEST_MAP;
    procedure Log(const AText: string);
    procedure LoadFromViewer;
    function CenterFromEdits: TLatLng;
    procedure ViewerMapClick(ASender: TObject; ALatLng: TLatLng);
    procedure ViewerMapRightClick(ASender: TObject; ALatLng: TLatLng);
    procedure ViewerMapZoom(ASender: TObject; AZoom: Integer);
    procedure ViewerRouteError(ASender: TObject; const AStatus: string);
  public
    /// <summary>Shows the test of AComponent (modal). Finds WebView2Loader.dll
    /// and asks for the Google Maps API key when it is not set. AComponent is
    /// only read.</summary>
    class procedure Execute(const AComponent: TEdgeGoogleMapViewer);
  end;

implementation

{$R *.dfm}

uses
  System.Math
  , System.IOUtils
  , System.Variants
  , System.Win.Registry
  , System.UITypes
  , Vcl.Dialogs
  , ToolsAPI
  ;

const
  LOADER_DLL = 'WebView2Loader.dll';
  {$IFDEF WIN64}
  IDE_PLATFORM = 'Win64';
  REDIST_ARCH = 'x64';
  {$ELSE}
  IDE_PLATFORM = 'Win32';
  REDIST_ARCH = 'x86';
  {$ENDIF}
  //Environment variable defined by the Setup ({app} folder)
  LIBRARY_DIR_MACRO = '$(GOOGLEMAPSDIR)';
  REG_SUBKEY = '\DelphiGoogleMap';
  REG_LOADER_VALUE = 'WebView2Loader' + IDE_PLATFORM;
  //Center of the test when the component has none (Milano, Duomo)
  DEFAULT_LATITUDE = 45.464211;
  DEFAULT_LONGITUDE = 9.191383;

var
  //API key typed in the test, kept for the IDE session only (never saved)
  GSessionApiKey: string;

{ WebView2 loader }

function ExpandIdeMacro(const AValue: string): string;
var
  LServices: IOTAServices;
begin
  Result := AValue;
  if Supports(BorlandIDEServices, IOTAServices, LServices) then
    try
      Result := LServices.ExpandRootMacro(AValue);
    except
      Result := AValue;
    end;
end;

function IdeRegistryKey: string;
var
  LServices: IOTAServices;
begin
  Result := '';
  if Supports(BorlandIDEServices, IOTAServices, LServices) then
    Result := LServices.GetBaseRegistryKey + REG_SUBKEY;
end;

function ReadSavedLoader: string;
var
  LRegistry: TRegistry;
begin
  Result := '';
  if IdeRegistryKey = '' then
    Exit;
  LRegistry := TRegistry.Create(KEY_READ);
  try
    LRegistry.RootKey := HKEY_CURRENT_USER;
    if LRegistry.OpenKeyReadOnly(IdeRegistryKey) and
      LRegistry.ValueExists(REG_LOADER_VALUE) then
      Result := LRegistry.ReadString(REG_LOADER_VALUE);
  finally
    LRegistry.Free;
  end;
end;

procedure SaveLoader(const AFileName: string);
var
  LRegistry: TRegistry;
begin
  if IdeRegistryKey = '' then
    Exit;
  LRegistry := TRegistry.Create(KEY_READ or KEY_WRITE);
  try
    LRegistry.RootKey := HKEY_CURRENT_USER;
    if LRegistry.OpenKey(IdeRegistryKey, True) then
      LRegistry.WriteString(REG_LOADER_VALUE, AFileName);
  finally
    LRegistry.Free;
  end;
end;

/// <summary>Folders of the active project where the application looks for the
/// loader: its output folder (with the platform of the IDE, that is the
/// bitness of the dll needed here) and the project folder.</summary>
procedure AddProjectFolders(const AFolders: TStrings);
var
  LProject: IOTAProject;
  LConfigs: IOTAProjectOptionsConfigurations;
  LProjectFolder, LOutput, LConfig: string;
begin
  LProject := GetActiveProject;
  if LProject = nil then
    Exit;
  LProjectFolder := ExtractFilePath(LProject.FileName);
  LOutput := '';
  try
    if Assigned(LProject.ProjectOptions) then
    begin
      LOutput := VarToStrDef(LProject.ProjectOptions.Values['OutputDir'], '');
      LConfig := 'Debug';
      if Supports(LProject.ProjectOptions, IOTAProjectOptionsConfigurations, LConfigs) and
        Assigned(LConfigs.ActiveConfiguration) then
        LConfig := LConfigs.ActiveConfiguration.Name;
      LOutput := StringReplace(LOutput, '$(Platform)', IDE_PLATFORM, [rfReplaceAll, rfIgnoreCase]);
      LOutput := StringReplace(LOutput, '$(Config)', LConfig, [rfReplaceAll, rfIgnoreCase]);
      LOutput := ExpandIdeMacro(LOutput);
    end;
  except
    LOutput := '';
  end;
  if LOutput <> '' then
  begin
    if TPath.IsRelativePath(LOutput) then
      LOutput := TPath.Combine(LProjectFolder, LOutput);
    AFolders.Add(TPath.GetFullPath(LOutput));
  end;
  AFolders.Add(LProjectFolder);
  AFolders.Add(TPath.Combine(LProjectFolder, IDE_PLATFORM));
end;

/// <summary>Folders of the library: the one of the Setup ($(GOOGLEMAPSDIR)),
/// and the ones above the design-time package (a working copy of the
/// repository, the cache of DPM with its Redist folder).</summary>
procedure AddLibraryFolders(const AFolders: TStrings);
var
  LLibrary, LFolder: string;
  I: Integer;
begin
  LLibrary := ExpandIdeMacro(LIBRARY_DIR_MACRO);
  if (LLibrary <> '') and (LLibrary <> LIBRARY_DIR_MACRO) then
    AFolders.Add(TPath.Combine(LLibrary, 'Demo\GoogleMaps\Bin\' + IDE_PLATFORM));
  LFolder := ExtractFileDir(GetModuleName(HInstance));
  for I := 1 to 6 do
  begin
    if LFolder = '' then
      Break;
    AFolders.Add(TPath.Combine(LFolder, 'Redist\WebView2\' + REDIST_ARCH));
    AFolders.Add(TPath.Combine(LFolder, 'Demo\GoogleMaps\Bin\' + IDE_PLATFORM));
    if ExtractFileDir(LFolder) = LFolder then
      Break;
    LFolder := ExtractFileDir(LFolder);
  end;
end;

function TryLoadLoader(const AFileName: string): Boolean;
begin
  Result := (AFileName <> '') and TFile.Exists(AFileName) and
    (LoadLibrary(PChar(AFileName)) <> 0);
end;

/// <summary>Makes the loader reachable by base name. The module is never
/// released: the IDE may open another test later. ASearched lists the files
/// tried, for the message when nothing is found.</summary>
function EnsureWebView2Loader(out AFrom: string; const ASearched: TStrings): Boolean;
var
  LFolders: TStringList;
  LFolder, LFile: string;
begin
  AFrom := '';
  //Already in the process (another test, another component) or on the PATH
  if GetModuleHandle(LOADER_DLL) <> 0 then
  begin
    AFrom := GetModuleName(GetModuleHandle(LOADER_DLL));
    Exit(True);
  end;
  if LoadLibrary(LOADER_DLL) <> 0 then
  begin
    AFrom := GetModuleName(GetModuleHandle(LOADER_DLL));
    Exit(True);
  end;

  LFile := ReadSavedLoader;
  if TryLoadLoader(LFile) then
  begin
    AFrom := LFile;
    Exit(True);
  end;

  LFolders := TStringList.Create;
  try
    LFolders.Duplicates := dupIgnore;
    LFolders.Sorted := False;
    AddProjectFolders(LFolders);
    AddLibraryFolders(LFolders);
    for LFolder in LFolders do
    begin
      LFile := TPath.Combine(LFolder, LOADER_DLL);
      if ASearched.IndexOf(LFile) >= 0 then
        Continue;
      ASearched.Add(LFile);
      if TryLoadLoader(LFile) then
      begin
        AFrom := LFile;
        Exit(True);
      end;
    end;
  finally
    LFolders.Free;
  end;
  Result := False;
end;

/// <summary>Last chance: the developer points at the dll, which is remembered
/// for this IDE (registry of the IDE, per platform).</summary>
function BrowseWebView2Loader(const ASearched: TStrings; out AFrom: string): Boolean;
var
  LDialog: TOpenDialog;
begin
  Result := False;
  AFrom := '';
  if MessageDlg(Format(
    '%s (%s, for the %s IDE) was not found. It is needed to run WebView2 ' +
    'inside the IDE, as it is next to your application at runtime.' + sLineBreak +
    sLineBreak + 'Searched:' + sLineBreak + '%s' + sLineBreak +
    'Do you want to select it?',
    [LOADER_DLL, REDIST_ARCH, IDE_PLATFORM, Trim(ASearched.Text)]),
    mtWarning, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  LDialog := TOpenDialog.Create(nil);
  try
    LDialog.Title := Format('Select %s (%s)', [LOADER_DLL, REDIST_ARCH]);
    LDialog.Filter := LOADER_DLL + '|' + LOADER_DLL;
    LDialog.Options := LDialog.Options + [ofFileMustExist];
    while LDialog.Execute do
    begin
      if TryLoadLoader(LDialog.FileName) then
      begin
        AFrom := LDialog.FileName;
        SaveLoader(AFrom);
        Exit(True);
      end;
      MessageDlg(Format('%s cannot be loaded: is it the %s version?',
        [LDialog.FileName, REDIST_ARCH]), mtError, [mbOK], 0);
    end;
  finally
    LDialog.Free;
  end;
end;

/// <summary>The light/dark theme of the IDE, as its own dialogs.</summary>
procedure ApplyIDETheme(const AForm: TForm);
var
  LTheming: IOTAIDEThemingServices;
begin
  if Supports(BorlandIDEServices, IOTAIDEThemingServices, LTheming) and
    LTheming.IDEThemingEnabled then
  begin
    LTheming.RegisterFormClass(TCustomFormClass(AForm.ClassType));
    LTheming.ApplyTheme(AForm);
  end;
end;

{ TEdgeGoogleMapTestForm }

class procedure TEdgeGoogleMapTestForm.Execute(const AComponent: TEdgeGoogleMapViewer);
var
  LSearched: TStringList;
  LFrom, LOldKey, LKey: string;
  LForm: TEdgeGoogleMapTestForm;
begin
  LSearched := TStringList.Create;
  try
    if not EnsureWebView2Loader(LFrom, LSearched) and
      not BrowseWebView2Loader(LSearched, LFrom) then
      Exit;
  finally
    LSearched.Free;
  end;

  //The key of the component (MapAPIKey is shared by all the instances), or
  //the one typed in a previous test, or ask for it
  LOldKey := TEdgeGoogleMapViewer.ApiKey;
  LKey := LOldKey;
  if LKey = '' then
    LKey := GSessionApiKey;
  if LKey = '' then
  begin
    if not InputQuery('Google Maps API key',
      #31'Google Maps API key (used for this IDE session only, not saved):', LKey) then
      Exit;
    LKey := Trim(LKey);
    if LKey = '' then
      Exit;
    GSessionApiKey := LKey;
  end;

  //WebView2 would create its data folder next to bds.exe
  TEdgeGoogleMapViewer.RegisterUserDataFolder(TPath.Combine(
    GetEnvironmentVariable('LOCALAPPDATA'), 'Ethea\DelphiGoogleMap\IDE\WebView2'));
  TEdgeGoogleMapViewer.RegisterGoogleMapsApiKey(LKey);
  try
    LForm := TEdgeGoogleMapTestForm.Create(nil);
    try
      ApplyIDETheme(LForm);
      LForm.Caption := Format('Test %s - TEdgeGoogleMapViewer %s',
        [AComponent.Name, DelphiGoogleMapViewerVersion]);
      LForm.Log('WebView2 loader: ' + LFrom);
      //A copy: the component on the form stays as it is
      LForm.FViewer.Assign(AComponent);
      if (LForm.FViewer.MapAddress = '') and (LForm.FViewer.MapLatitude = 0) and
        (LForm.FViewer.MapLongitude = 0) then
      begin
        LForm.FViewer.MapLatitude := DEFAULT_LATITUDE;
        LForm.FViewer.MapLongitude := DEFAULT_LONGITUDE;
      end;
      LForm.LoadFromViewer;
      LForm.ShowModal;
    finally
      LForm.Free;
    end;
  finally
    //Not left in the class var: it would be saved in the DFM of every form
    //with a TEdgeGoogleMapViewer
    TEdgeGoogleMapViewer.RegisterGoogleMapsApiKey(LOldKey);
  end;
end;

procedure TEdgeGoogleMapTestForm.FormCreate(Sender: TObject);
var
  LMapType: TGoogleMapTypeId;
  LScheme: TGoogleMapColorScheme;
  LMode: TGoogleRouteModeId;
begin
  for LMapType := Low(TGoogleMapTypeId) to High(TGoogleMapTypeId) do
    cbMapType.Items.Add(AGoogleMapTypeId[LMapType]);
  for LScheme := Low(TGoogleMapColorScheme) to High(TGoogleMapColorScheme) do
    cbColorScheme.Items.Add(AGoogleMapColorScheme[LScheme]);
  for LMode := Low(TGoogleRouteModeId) to High(TGoogleRouteModeId) do
    cbRouteMode.Items.Add(AGoogleRouteModeId[LMode]);

  FViewer := TEdgeGoogleMapViewer.Create(Self);
  FViewer.Parent := PanelMap;
  FViewer.Align := alClient;
  FViewer.OnMapClick := ViewerMapClick;
  FViewer.OnMapRightClick := ViewerMapRightClick;
  FViewer.OnMapZoom := ViewerMapZoom;
  FViewer.OnRouteError := ViewerRouteError;
end;

procedure TEdgeGoogleMapTestForm.LoadFromViewer;
begin
  FUpdating := True;
  try
    cbMapType.ItemIndex := Ord(FViewer.MapTypeId);
    cbColorScheme.ItemIndex := Ord(FViewer.MapColorScheme);
    udZoom.Position := FViewer.MapZoom;
    chkTraffic.Checked := FViewer.MapShowTrafficLayer;
    chkBicycling.Checked := FViewer.MapShowBicyclingLayer;
    chkStreetView.Checked := FViewer.MapShowStreetViewControl;
    chkFullScreen.Checked := FViewer.MapShowFullScreenControl;
    chkZoomControl.Checked := FViewer.MapShowZoomControl;
    chkTypeControl.Checked := FViewer.MapShowTypeControl;
    edAddress.Text := FViewer.MapAddress;
    if (FViewer.MapLatitude = 0) and (FViewer.MapLongitude = 0) then
    begin
      //Map centered on an address: its coordinates are not known here, so the
      //random points start from a default center (a click on the map moves it)
      edLatitude.Text := TEdgeGoogleMapViewer.CoordToText(DEFAULT_LATITUDE);
      edLongitude.Text := TEdgeGoogleMapViewer.CoordToText(DEFAULT_LONGITUDE);
    end
    else
    begin
      edLatitude.Text := TEdgeGoogleMapViewer.CoordToText(FViewer.MapLatitude);
      edLongitude.Text := TEdgeGoogleMapViewer.CoordToText(FViewer.MapLongitude);
    end;
    edStart.Text := FViewer.MapStartAddress;
    edDestination.Text := FViewer.MapDestinationAddress;
    cbRouteMode.ItemIndex := Ord(FViewer.MapRouteModeId);
    chkDirectionsPanel.Checked := FViewer.MapShowDirectionsPanel;
    memoWaypoints.Lines.Assign(FViewer.MapWaypoints);
    chkOptimize.Checked := FViewer.MapOptimizeWaypoints;
  finally
    FUpdating := False;
  end;
end;

procedure TEdgeGoogleMapTestForm.FormShow(Sender: TObject);
begin
  //The map is shown when the window exists: WebView2 needs its handle
  PostMessage(Handle, WM_SHOW_TEST_MAP, 0, 0);
end;

procedure TEdgeGoogleMapTestForm.WMShowTestMap(var Message: TMessage);
begin
  try
    Screen.Cursor := crHourGlass;
    try
      FViewer.MapVisible := True;
    finally
      Screen.Cursor := crDefault;
    end;
    Log('Map shown: click on the map to choose the center of the random points');
  except
    on E: Exception do
    begin
      Log('Error: ' + E.Message);
      MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TEdgeGoogleMapTestForm.Log(const AText: string);
begin
  memoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AText);
end;

function TEdgeGoogleMapTestForm.CenterFromEdits: TLatLng;
begin
  Result.Latitude := TEdgeGoogleMapViewer.TextToCoord(Trim(edLatitude.Text));
  Result.Longitude := TEdgeGoogleMapViewer.TextToCoord(Trim(edLongitude.Text));
  Result.Description := '';
end;

procedure TEdgeGoogleMapTestForm.cbMapTypeChange(Sender: TObject);
begin
  if not FUpdating and (cbMapType.ItemIndex >= 0) then
    FViewer.MapTypeId := TGoogleMapTypeId(cbMapType.ItemIndex);
end;

procedure TEdgeGoogleMapTestForm.cbColorSchemeChange(Sender: TObject);
begin
  if not FUpdating and (cbColorScheme.ItemIndex >= 0) then
    FViewer.MapColorScheme := TGoogleMapColorScheme(cbColorScheme.ItemIndex);
end;

procedure TEdgeGoogleMapTestForm.edZoomChange(Sender: TObject);
begin
  if not FUpdating and FViewer.MapVisible then
    FViewer.MapZoom := udZoom.Position;
end;

procedure TEdgeGoogleMapTestForm.LayerCheckClick(Sender: TObject);
begin
  if FUpdating then
    Exit;
  if Sender = chkTraffic then
    FViewer.MapShowTrafficLayer := chkTraffic.Checked
  else if Sender = chkBicycling then
    FViewer.MapShowBicyclingLayer := chkBicycling.Checked
  else if Sender = chkStreetView then
    FViewer.MapShowStreetViewControl := chkStreetView.Checked
  else if Sender = chkFullScreen then
    FViewer.MapShowFullScreenControl := chkFullScreen.Checked
  else if Sender = chkZoomControl then
    FViewer.MapShowZoomControl := chkZoomControl.Checked
  else if Sender = chkTypeControl then
    FViewer.MapShowTypeControl := chkTypeControl.Checked
  else if Sender = chkDirectionsPanel then
    FViewer.MapShowDirectionsPanel := chkDirectionsPanel.Checked;
end;

procedure TEdgeGoogleMapTestForm.btnGotoAddressClick(Sender: TObject);
begin
  FViewer.GotoAddress(Trim(edAddress.Text));
  Log('GotoAddress: ' + Trim(edAddress.Text));
end;

procedure TEdgeGoogleMapTestForm.btnGotoLocationClick(Sender: TObject);
var
  LCenter: TLatLng;
begin
  LCenter := CenterFromEdits;
  FViewer.GotoLocation(LCenter, True);
  Log(Format('GotoLocation: %s, %s', [edLatitude.Text, edLongitude.Text]));
end;

procedure TEdgeGoogleMapTestForm.btnRouteClick(Sender: TObject);
begin
  FViewer.MapStartAddress := Trim(edStart.Text);
  FViewer.MapDestinationAddress := Trim(edDestination.Text);
  FViewer.MapRouteModeId := TGoogleRouteModeId(cbRouteMode.ItemIndex);
  FViewer.MapShowDirectionsPanel := chkDirectionsPanel.Checked;
  FViewer.MapWaypoints := memoWaypoints.Lines;
  FViewer.MapOptimizeWaypoints := chkOptimize.Checked;
  FViewer.RouteByAddresses;
  Log(Format('RouteByAddresses: %s -> %s (%d waypoints)',
    [FViewer.MapStartAddress, FViewer.MapDestinationAddress,
     FViewer.MapWaypoints.Count]));
end;

procedure TEdgeGoogleMapTestForm.btnRandomPointsClick(Sender: TObject);
const
  KM_PER_DEGREE = 111.32;
var
  LCount, I, LZoom: Integer;
  LRadiusKm, LDistance, LAngle, LMetersPerPixel: Double;
  LPoint: TLatLng;
begin
  FRandomCenter := CenterFromEdits;
  LCount := udCount.Position;
  LRadiusKm := udRadius.Position;

  //Zoom that shows the whole circle: Google meters per pixel at zoom 0
  //is 156543.03392 * cos(latitude)
  LMetersPerPixel := 2 * LRadiusKm * 1000 / Max(Min(PanelMap.Width, PanelMap.Height) * 0.8, 100);
  LZoom := Floor(Log2(156543.03392 * Cos(DegToRad(FRandomCenter.Latitude)) / LMetersPerPixel));
  LZoom := EnsureRange(LZoom, 1, 20);

  FViewer.ClearMarkers;
  FViewer.ClearCircles;
  FViewer.MapZoom := LZoom;
  FUpdating := True;
  try
    udZoom.Position := LZoom;
  finally
    FUpdating := False;
  end;
  FViewer.GotoLocation(FRandomCenter, False);
  FViewer.PutCircle(FRandomCenter, LRadiusKm * 1000, False, False, True, False,
    '#1A73E8', 0.8, 2, '#1A73E8', 0.08);

  //Uniform in the circle: the distance grows with the square root
  SetLength(FRandomPoints, LCount);
  for I := 0 to LCount - 1 do
  begin
    LDistance := LRadiusKm * Sqrt(Random);
    LAngle := 2 * Pi * Random;
    LPoint.Latitude := FRandomCenter.Latitude + LDistance * Cos(LAngle) / KM_PER_DEGREE;
    LPoint.Longitude := FRandomCenter.Longitude + LDistance * Sin(LAngle) /
      (KM_PER_DEGREE * Max(Cos(DegToRad(FRandomCenter.Latitude)), 0.01));
    LPoint.Latitude := EnsureRange(LPoint.Latitude, -85, 85);
    if LPoint.Longitude > 180 then
      LPoint.Longitude := LPoint.Longitude - 360
    else if LPoint.Longitude < -180 then
      LPoint.Longitude := LPoint.Longitude + 360;
    LPoint.Description := Format('Point %d', [I + 1]);
    FRandomPoints[I] := LPoint;
    FViewer.PutMarker(LPoint, LPoint.Description, maNONE, IntToStr(I + 1),
      Format('<b>Point %d</b><br>%s, %s', [I + 1,
        TEdgeGoogleMapViewer.CoordToText(LPoint.Latitude),
        TEdgeGoogleMapViewer.CoordToText(LPoint.Longitude)]));
  end;
  btnRandomRoute.Enabled := True;
  Log(Format('%d random points within %g km of %s, %s',
    [LCount, LRadiusKm, edLatitude.Text, edLongitude.Text]));
end;

procedure TEdgeGoogleMapTestForm.btnRandomRouteClick(Sender: TObject);
begin
  if Length(FRandomPoints) = 0 then
    Exit;
  //Round trip from the center through the random points
  FViewer.MapStartLatitude := FRandomCenter.Latitude;
  FViewer.MapStartLongitude := FRandomCenter.Longitude;
  FViewer.MapDestinationLatitude := FRandomCenter.Latitude;
  FViewer.MapDestinationLongitude := FRandomCenter.Longitude;
  FViewer.MapRouteModeId := TGoogleRouteModeId(cbRouteMode.ItemIndex);
  FViewer.MapShowDirectionsPanel := chkDirectionsPanel.Checked;
  FViewer.MapOptimizeWaypoints := chkOptimize.Checked;
  FViewer.RouteByLocations(FRandomPoints);
  Log(Format('RouteByLocations through %d points (optimized: %s)',
    [Length(FRandomPoints), BoolToStr(chkOptimize.Checked, True)]));
end;

procedure TEdgeGoogleMapTestForm.btnClearClick(Sender: TObject);
begin
  FViewer.ClearMarkers;
  FViewer.ClearCircles;
  FViewer.ClearPolylines;
  FViewer.ClearPolygons;
  //Removes the route and its panel
  FViewer.ExecuteScript('SetMapShowDirectionsPanel(false, true)');
  FRandomPoints := nil;
  btnRandomRoute.Enabled := False;
  Log('Map cleared');
end;

procedure TEdgeGoogleMapTestForm.ViewerMapClick(ASender: TObject; ALatLng: TLatLng);
begin
  edLatitude.Text := TEdgeGoogleMapViewer.CoordToText(ALatLng.Latitude);
  edLongitude.Text := TEdgeGoogleMapViewer.CoordToText(ALatLng.Longitude);
  Log(Format('OnMapClick: %s, %s', [edLatitude.Text, edLongitude.Text]));
end;

procedure TEdgeGoogleMapTestForm.ViewerMapRightClick(ASender: TObject; ALatLng: TLatLng);
begin
  Log(Format('OnMapRightClick: %s, %s', [
    TEdgeGoogleMapViewer.CoordToText(ALatLng.Latitude),
    TEdgeGoogleMapViewer.CoordToText(ALatLng.Longitude)]));
end;

procedure TEdgeGoogleMapTestForm.ViewerMapZoom(ASender: TObject; AZoom: Integer);
begin
  FUpdating := True;
  try
    udZoom.Position := AZoom;
  finally
    FUpdating := False;
  end;
  Log(Format('OnMapZoom: %d', [AZoom]));
end;

procedure TEdgeGoogleMapTestForm.ViewerRouteError(ASender: TObject; const AStatus: string);
begin
  Log('OnRouteError: ' + AStatus);
  MessageDlg('Route not available: ' + AStatus, mtWarning, [mbOK], 0);
end;

initialization
  Randomize;

end.
