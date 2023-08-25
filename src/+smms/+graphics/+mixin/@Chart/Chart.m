classdef Chart < handle ...
    & matlab.mixin.Heterogeneous ...
    & matlab.mixin.SetGet ...
    & dynamicprops
  %% CHART
  
  
  
  %% PUBLIC TRANSIENT PROPERTIES
  properties ( Transient , NonCopyable )
    
    % Child objects as drawn by the chart, can be a PLOT, a QUIVER3, SCATTER, or
    % any other mid-level graphics object
    Children (:, 1) = gobjects(0, 1)
    
    % User data field
    UserData = []
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
%     % Tiled chart layout options array
%     Layout
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = { ?graphics.Chart } )
    
    % Parent graphics object of this chart
    Parent
    
    % Current axes to plot into. Needed so that subclasses can call parent's
    % method and won't override the axes
    Axes
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private , Constant )
    
    ExposedProperties = { ...
        'AmbientLightColor' ...
      ... % Box
      , 'Box' ...
      , 'BoxStyle' ...
      ... % Camera
      , 'CameraPosition' ...
      , 'CameraPositionMode' ...
      , 'CameraTarget' ...
      , 'CameraTargetMode' ...
      , 'CameraUpVector' ...
      , 'CameraUpVectorMode' ...
      , 'CameraViewAngle' ...
      , 'CameraViewAngleMode' ...
      ... % Clipping
      , 'Clipping' ...
      , 'ClippingStyle' ...
      ... % Color
      , 'Color' ...
      , 'ColorOrder' ...
      , 'ColorOrderIndex' ...
      , 'ColorScale' ...
      ... % Data aspect ratio
      , 'DataAspectRatio' ...
      , 'DataAspectRatioMode' ...
      ... % Font
      , 'FontAngle' ...
      , 'FontName' ...
      , 'FontSize' ...
      , 'FontSizeMode' ...
      , 'FontSmoothing' ...
      , 'FontUnits' ...
      , 'FontWeight' ...
      ... % Grid
      , 'GridAlpha' ...
      , 'GridAlphaMode' ...
      , 'GridColor' ... ...
      , 'GridColorMode' ... ...
      , 'GridLineStyle' ...
      ... % Layout options ...
      , 'Layout' ...
      ... % Label
      , 'LabelFontSizeMultiplier' ...
      ... % Line
      , 'LineStyleOrder' ...
      , 'LineStyleOrderIndex' ...
      , 'LineWidth' ...
      ... % Minor grid ...
      , 'MinorGridAlpha' ...
      , 'MinorGridAlphaMode' ...
      , 'MinorGridColor' ...
      , 'MinorGridColorMode' ...
      , 'MinorGridLineStyle' ...
      ... % Next
      , 'NextPlot' ...
      , 'NextSeriesIndex' ...
      ... % Plot box aspect ratio
      , 'PlotBoxAspectRatio' ...
      , 'PlotBoxAspectRatioMode' ...
      ... % Positions and units
      , 'Position' ...
      , 'PositionConstraint' ...
      , 'InnerPosition' ...
      , 'OuterPosition' ...
      , 'TightInset' ...
      , 'Units' ...
      ... % Projection
      , 'Projection' ...
      ... % Subtitle
      , 'Subtitle' ...
      , 'SubtitleFontWeight' ...
      ... % Title
      , 'Title' ...
      , 'TitleFontSizeMultiplier' ...
      , 'TitleFontWeight' ...
      , 'TitleHorizontalAlignment' ...
      ... % Tag
      , 'Tag' ...
      ... % Ticks
      , 'TickDir' ...
      , 'TickDirMode' ...
      , 'TickLabelInterpreter' ...
      , 'TickLength' ...
      ... % View
      , 'View' ...
      , 'Visible' ...
      ... % X-Axis
      , 'XAxis' ...
      , 'XAxisLocation' ...
      , 'XColor' ...
      , 'XColorMode' ...
      , 'XDir' ...
      , 'XGrid' ...
      , 'XLabel' ...
      , 'XLim' ...
      , 'XLimMode' ...
      , 'XLimitMethod' ...
      , 'XMinorGrid' ...
      , 'XMinorTick' ...
      , 'XScale' ...
      , 'XTick' ...
      , 'XTickLabel' ...
      , 'XTickLabelMode' ...
      , 'XTickLabelRotation' ...
      , 'XTickLabelRotationMode' ...
      , 'XTickMode' ...
      ... % Y-Axis
      , 'YAxis' ...
      , 'YAxisLocation' ...
      , 'YColor' ...
      , 'YColorMode' ...
      , 'YDir' ...
      , 'YGrid' ...
      , 'YLabel' ...
      , 'YLim' ...
      , 'YLimMode' ...
      , 'YLimitMethod' ...
      , 'YMinorGrid' ...
      , 'YMinorTick' ...
      , 'YScale' ...
      , 'YTick' ...
      , 'YTickLabel' ...
      , 'YTickLabelMode' ...
      , 'YTickLabelRotation' ...
      , 'YTickLabelRotationMode' ...
      , 'YTickMode' ...
      ... % Z-Axis
      , 'ZAxis' ...
      , 'ZAxisLocation' ...
      , 'ZColor' ...
      , 'ZColorMode' ...
      , 'ZDir' ...
      , 'ZGrid' ...
      , 'ZLabel' ...
      , 'ZLim' ...
      , 'ZLimMode' ...
      , 'ZLimitMethod' ...
      , 'ZMinorGrid' ...
      , 'ZMinorTick' ...
      , 'ZScale' ...
      , 'ZTick' ...
      , 'ZTickLabel' ...
      , 'ZTickLabelMode' ...
      , 'ZTickLabelRotation' ...
      , 'ZTickLabelRotationMode' ...
      , 'ZTickMode' ...
    };
    
  end
  
  
  
  %% PRIVATE PROPERTIES
  properties ( Access = private )
    
    % Flag wheter the chart object is set up or not
    ChartIsSetup (1, 1) logical = false
    
    DynamicProperties (:, 1) = meta.DynamicProperty.empty(0, 1);
    
  end
  
  
  
  %% Events
  events
    
    PreSetup
    PostSetup
    PreUpdate
    PostUpdate
    PreDecorate
    PostDecorate
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Chart(varargin)
      %% CHART
      
      
      
      % Parents' constructors
      obj@handle();
      obj@matlab.mixin.Heterogeneous();
      obj@matlab.mixin.SetGet();
      
      % Get public properties so we know how many arguments we need
      mc = meta.class.fromName(class(obj));
      % Remove non-public properties, transient properties, non-copyable
      % properties, or hidden properties
      pl = mc.PropertyList;
      pl(~strcmp({ pl.SetAccess }, 'public') | [ pl.Transient ] | [ pl.NonCopyable ] | [ pl.Hidden ] | [ pl.HasDefault ]) = [];
      np = numel(pl);
      nin = 2 * np;
      narginchk(nin, Inf);
      
      % Import some of MATLAB's internal functions
      import matlab.graphics.chart.internal.inputparsingutils.peelFirstArgParent
      import matlab.graphics.chart.internal.inputparsingutils.getParent
      
      % Check for first argument parent.
      throwForInvalid = true;
      supportDoubleAxesHandle = true;
      [parent, args] = peelFirstArgParent(varargin, throwForInvalid, supportDoubleAxesHandle);
      % Check for any parent given the currently processed input data
      [parent, hasParent] = getParent(parent, args, 2);
      % And find a parent object
      [parent, currentAxes, nextplot] = prepareParent(parent, hasParent, true);
      
      % Associated current axes and its parent
      obj.Axes   = currentAxes;
      obj.Parent = parent;
      
      % Setup exposed properties
      exposeProperties(obj);
      
      % Set properties from user-defined arguments
      if numel(args) > 1
        set(obj, args(1:2:end), args(2:2:end));
      end
      
      % And setup chart object
      setup(obj);
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function flag = ishghandle(obj)
      %% ISHGHANDLE
      
      
      
      flag = isa(obj, 'smms.graphics.mixin.Chart');
      
    end
    
    
    function flag = isgraphics(obj)
      %% ISGRAPHICS
      
      
      
      flag = isa(obj, 'smms.graphics.mixin.Chart');
      
    end
    
  end
  
  
  
  %% FINAL PUBLIC METHODS
  methods ( Sealed )
    
    function setup(obj)
      %% SETUP
      
      
      
      % Ensure object is set up
      if ~obj.ChartIsSetup
        % Trigger pre event
        notify(obj, 'PreSetup');
        
        % Call actual setup implementation
        setupImpl(obj);
        
        % Trigger post event
        notify(obj, 'PostSetup');
      
        % Update the drawing
        update(obj);
        
        % Decorate drawing
        decorate(obj);
        
        % And make the associated figure visible
        set(ancestor(obj.Parent, 'figure'), 'Visible', 'on');
        
      end
      
    end
    
    
    function update(obj)
      %% UPDATE
      
      
      
      % Loop over all given objects
      nobj = numel(obj);
      for iobj = 1:nobj
        % Get specific object
        obj_ = obj(iobj);
        
        % Ensure updates are only performed as long as the parent graphics object
        % exists and is valid
        if ~isempty(obj_.Axes) && isvalid(obj_.Axes) && ishghandle(obj_.Axes) ...
            && ~isempty(obj_.Parent) && isvalid(obj_.Parent) && ishghandle(obj_.Parent)
          % Trigger pre event
          notify(obj_, 'PreUpdate');
          
          % Call actual update implementation
          updateImpl(obj_);
          
          % Trigger post event
          notify(obj_, 'PostUpdate');
          
          % Update drawing
          drawnow(obj_, 'limitrate', 'nocallbacks');
          
        end
        
      end
      
    end
    
    
    function decorate(obj)
      %% DECORATE
      
      
      
      % Ensure decorates are only performed as long as the parent graphics
      % object exists and is valid
      if ~isempty(obj.Axes) && isvalid(obj.Axes) && ishghandle(obj.Axes) ...
          && ~isempty(obj.Parent) && isvalid(obj.Parent) && ishghandle(obj.Parent)
        % Trigger pre event
        notify(obj, 'PreDecorate');
        
        % Call actual decorate implementation
        decorateImpl(obj);
        
        % Trigger post event
        notify(obj, 'PostDecorate');
        
      end
      
    end
    
    
    function drawnow(obj, varargin)
      %% DRAWNOW
      
      
      
      % DRAWNOW(OBJ)
      % DRAWNOW(OBJ, ...)
      narginchk(1, Inf);
      
      % DRAWNOW(___)
      nargoutchk(0, 0);
      
      % Call the drawnow method as requested
      drawnow(varargin{:});
      
    end
    
  end
  
  
  
  %% INTERNAL ABSTRACT CHART METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
    end
    
    
    function h = getAxes(obj)
      %% GETAXES
      
      
      
      % The `Axes` property is an axes object
      h = obj.Axes;
      
    end
    
    
    function h = getLayout(obj)
      %% GETLAYOUT
      
      
      
      h = findobj(obj.Parent, 'Type', 'TiledLayout');
      
      if isempty(h)
        h = tiledlayout(obj.Parent, 'flow');
        
      end
      
    end
    
  end
  
  
  
  %% INTERNAL FINAL METHODS
  methods ( Sealed , Access = private )
    
    function exposeProperties(obj)
      %% EXPOSEPROPERTIES
      
      
      
      % Get list of properties we expose
      props = obj.ExposedProperties;
      nprops = numel(props);
      
      % Loop over all properties
      for iprop = 1:nprops
        
        % Property name
        prop = props{iprop};
        
        % Dynamic property object
        p = addprop(obj, prop);
        
        % Configure dynamic property
        p.AbortSet    = true;
        p.Dependent   = true;
        p.GetMethod   = @(o) getDynamicProperty(o, prop);
        p.NonCopyable = true;
        p.SetMethod   = @(o, v) setDynamicProperty(o, prop, v);
        p.Transient   = true;
        
        % And store dynamic property locally
        obj.DynamicProperties(iprop) = p;
        
      end
      
    end
    
    
    function varargout = getDynamicProperty(obj, v)
      %% GETDYNAMICPROPERTY
      
      
      
      [varargout{1:nargout}] = get(obj.Axes, v);
      
    end
    
    
    function setDynamicProperty(obj, p, v)
      %% SETDYNAMICPROPERTY
      
      
      
      set(obj.Axes, p, v);
      
    end
    
  end
  
end


function [parent, currentAxes, nextplot] = prepareParent(parent, hasParent, showInteractionInfoPanel)
%% PREPAREPARENT



% Some parent object was provided...
if hasParent
  % Handle scalar cases only
  if isscalar(parent)
    % If it is a figure object, create a new axes
    if isgraphics(parent, 'Figure')
      currentAxes = newplot();
      nextplot = currentAxes.NextPlot;
      
    % If it is a TiledLayout object, get a new axes inside this one
    elseif isgraphics(parent, 'TiledLayout')
      currentAxes = nexttile(parent);
      nextplot = currentAxes.NextPlot;
      
    end
  
  % Case of non-scalar parent objects
  else
    throwAsCaller(MException(message('MATLAB:graphics:axescheck:NonScalarHandle')));
    
  end

% No parent object was provided at all
else
  showInteractionInfoPanel = showInteractionInfoPanel && isempty(get(groot(), 'CurrentFigure'));
  currentAxes = newplot();
  parent      = currentAxes.Parent;
  nextplot    = currentAxes.NextPlot;
    
  if showInteractionInfoPanel
    matlab.graphics.internal.InteractionInfoPanel.maybeShow(parent);
  end
  
end


end
