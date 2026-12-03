object EdgeGoogleMapTestForm: TEdgeGoogleMapTestForm
  Left = 0
  Top = 0
  Caption = 'Test TEdgeGoogleMapViewer'
  ClientHeight = 720
  ClientWidth = 1200
  Color = clBtnFace
  Constraints.MinHeight = 500
  Constraints.MinWidth = 1060
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object PanelHeader: TPanel
    Left = 0
    Top = 0
    Width = 1200
    Height = 200
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object gbMap: TGroupBox
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 234
      Height = 194
      Align = alLeft
      Caption = 'Map'
      TabOrder = 0
      object lbMapType: TLabel
        Left = 8
        Top = 22
        Width = 51
        Height = 15
        Caption = 'Map type'
      end
      object lbColorScheme: TLabel
        Left = 8
        Top = 51
        Width = 71
        Height = 15
        Caption = 'Color scheme'
      end
      object lbZoom: TLabel
        Left = 8
        Top = 80
        Width = 32
        Height = 15
        Caption = 'Zoom'
      end
      object cbMapType: TComboBox
        Left = 88
        Top = 19
        Width = 122
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbMapTypeChange
      end
      object cbColorScheme: TComboBox
        Left = 88
        Top = 48
        Width = 122
        Height = 23
        Style = csDropDownList
        TabOrder = 1
        OnChange = cbColorSchemeChange
      end
      object edZoom: TEdit
        Left = 88
        Top = 77
        Width = 45
        Height = 23
        TabOrder = 2
        Text = '15'
        OnChange = edZoomChange
      end
      object udZoom: TUpDown
        Left = 133
        Top = 77
        Width = 16
        Height = 23
        Associate = edZoom
        Min = 1
        Max = 21
        Position = 15
        TabOrder = 3
      end
      object chkTraffic: TCheckBox
        Left = 8
        Top = 110
        Width = 100
        Height = 17
        Caption = 'Traffic'
        TabOrder = 4
        OnClick = LayerCheckClick
      end
      object chkBicycling: TCheckBox
        Left = 110
        Top = 110
        Width = 100
        Height = 17
        Caption = 'Bicycling'
        TabOrder = 5
        OnClick = LayerCheckClick
      end
      object chkStreetView: TCheckBox
        Left = 8
        Top = 136
        Width = 100
        Height = 17
        Caption = 'Street View'
        TabOrder = 6
        OnClick = LayerCheckClick
      end
      object chkFullScreen: TCheckBox
        Left = 110
        Top = 136
        Width = 100
        Height = 17
        Caption = 'Full screen'
        TabOrder = 7
        OnClick = LayerCheckClick
      end
      object chkZoomControl: TCheckBox
        Left = 8
        Top = 162
        Width = 100
        Height = 17
        Caption = 'Zoom control'
        TabOrder = 8
        OnClick = LayerCheckClick
      end
      object chkTypeControl: TCheckBox
        Left = 110
        Top = 162
        Width = 120
        Height = 17
        Caption = 'Map type control'
        TabOrder = 9
        OnClick = LayerCheckClick
      end
    end
    object gbNavigation: TGroupBox
      AlignWithMargins = True
      Left = 229
      Top = 3
      Width = 262
      Height = 194
      Align = alLeft
      Caption = 'Navigation'
      TabOrder = 1
      object lbAddress: TLabel
        Left = 8
        Top = 20
        Width = 42
        Height = 15
        Caption = 'Address'
      end
      object lbLatitude: TLabel
        Left = 8
        Top = 94
        Width = 43
        Height = 15
        Caption = 'Latitude'
      end
      object lbLongitude: TLabel
        Left = 106
        Top = 94
        Width = 54
        Height = 15
        Caption = 'Longitude'
      end
      object lbClickHint: TLabel
        Left = 8
        Top = 170
        Width = 220
        Height = 15
        Caption = 'Click on the map to set Latitude/Longitude'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGrayText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
      end
      object edAddress: TEdit
        Left = 8
        Top = 37
        Width = 244
        Height = 23
        TabOrder = 0
      end
      object btnGotoAddress: TButton
        Left = 152
        Top = 64
        Width = 100
        Height = 25
        Caption = 'Goto address'
        TabOrder = 1
        OnClick = btnGotoAddressClick
      end
      object edLatitude: TEdit
        Left = 8
        Top = 111
        Width = 92
        Height = 23
        TabOrder = 2
      end
      object edLongitude: TEdit
        Left = 106
        Top = 111
        Width = 92
        Height = 23
        TabOrder = 3
      end
      object btnGotoLocation: TButton
        Left = 152
        Top = 139
        Width = 100
        Height = 25
        Caption = 'Goto location'
        TabOrder = 4
        OnClick = btnGotoLocationClick
      end
    end
    object gbRouting: TGroupBox
      AlignWithMargins = True
      Left = 497
      Top = 3
      Width = 332
      Height = 194
      Align = alLeft
      Caption = 'Routing'
      TabOrder = 2
      object lbStart: TLabel
        Left = 8
        Top = 22
        Width = 24
        Height = 15
        Caption = 'Start'
      end
      object lbDestination: TLabel
        Left = 8
        Top = 51
        Width = 60
        Height = 15
        Caption = 'Destination'
      end
      object lbMode: TLabel
        Left = 8
        Top = 80
        Width = 31
        Height = 15
        Caption = 'Mode'
      end
      object lbWaypoints: TLabel
        Left = 8
        Top = 108
        Width = 56
        Height = 15
        Caption = 'Waypoints'
      end
      object edStart: TEdit
        Left = 80
        Top = 19
        Width = 242
        Height = 23
        TabOrder = 0
      end
      object edDestination: TEdit
        Left = 80
        Top = 48
        Width = 242
        Height = 23
        TabOrder = 1
      end
      object cbRouteMode: TComboBox
        Left = 80
        Top = 77
        Width = 110
        Height = 23
        Style = csDropDownList
        TabOrder = 2
      end
      object chkDirectionsPanel: TCheckBox
        Left = 200
        Top = 80
        Width = 122
        Height = 17
        Caption = 'Directions panel'
        TabOrder = 3
        OnClick = LayerCheckClick
      end
      object memoWaypoints: TMemo
        Left = 80
        Top = 105
        Width = 242
        Height = 52
        Hint =
          'One waypoint per line: an address or "lat,lng" (decimal point),' +
          ' max 25'
        ParentShowHint = False
        ScrollBars = ssVertical
        ShowHint = True
        TabOrder = 4
      end
      object chkOptimize: TCheckBox
        Left = 80
        Top = 167
        Width = 120
        Height = 17
        Hint = 'Let Google reorder the waypoints to get the shortest route'
        Caption = 'Optimize order'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 5
      end
      object btnRoute: TButton
        Left = 222
        Top = 163
        Width = 100
        Height = 25
        Caption = 'Route'
        TabOrder = 6
        OnClick = btnRouteClick
      end
    end
    object gbRandom: TGroupBox
      AlignWithMargins = True
      Left = 835
      Top = 3
      Width = 362
      Height = 194
      Align = alClient
      Caption = 'Random points'
      TabOrder = 3
      object lbCount: TLabel
        Left = 8
        Top = 22
        Width = 33
        Height = 15
        Caption = 'Points'
      end
      object lbRadius: TLabel
        Left = 8
        Top = 51
        Width = 63
        Height = 15
        Caption = 'Radius (km)'
      end
      object lbRandomHint: TLabel
        Left = 8
        Top = 78
        Width = 190
        Height = 30
        AutoSize = False
        Caption = 'Around Latitude/Longitude of Navigation (click on the map)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGrayText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        WordWrap = True
      end
      object edCount: TEdit
        Left = 80
        Top = 19
        Width = 45
        Height = 23
        TabOrder = 0
        Text = '10'
      end
      object udCount: TUpDown
        Left = 125
        Top = 19
        Width = 16
        Height = 23
        Hint = 'A route can have at most 25 waypoints'
        Associate = edCount
        Min = 1
        Max = 25
        ParentShowHint = False
        Position = 10
        ShowHint = True
        TabOrder = 1
      end
      object edRadius: TEdit
        Left = 80
        Top = 48
        Width = 45
        Height = 23
        TabOrder = 2
        Text = '5'
      end
      object udRadius: TUpDown
        Left = 125
        Top = 48
        Width = 16
        Height = 23
        Associate = edRadius
        Min = 1
        Max = 500
        Position = 5
        TabOrder = 3
      end
      object btnRandomPoints: TButton
        Left = 8
        Top = 110
        Width = 180
        Height = 25
        Caption = 'Generate random points'
        TabOrder = 4
        OnClick = btnRandomPointsClick
      end
      object btnRandomRoute: TButton
        Left = 8
        Top = 137
        Width = 180
        Height = 25
        Hint =
          'Round trip from the center through the points (Mode, Directions' +
          ' panel and Optimize order of Routing)'
        Caption = 'Route through the points'
        Enabled = False
        ParentShowHint = False
        ShowHint = True
        TabOrder = 5
        OnClick = btnRandomRouteClick
      end
      object btnClear: TButton
        Left = 8
        Top = 164
        Width = 180
        Height = 25
        Caption = 'Clear map'
        TabOrder = 6
        OnClick = btnClearClick
      end
    end
  end
  object PanelMap: TPanel
    Left = 0
    Top = 200
    Width = 1200
    Height = 440
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
  end
  object PanelFooter: TPanel
    Left = 0
    Top = 640
    Width = 1200
    Height = 80
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object memoLog: TMemo
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 1098
      Height = 74
      Align = alClient
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 0
    end
    object btnClose: TButton
      AlignWithMargins = True
      Left = 1107
      Top = 3
      Width = 90
      Height = 74
      Align = alRight
      Cancel = True
      Caption = 'Close'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
