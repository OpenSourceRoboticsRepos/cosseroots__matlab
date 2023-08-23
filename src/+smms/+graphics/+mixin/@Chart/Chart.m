classdef Chart < handle ...
    & matlab.mixin.Heterogeneous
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
    
    % Tiled chart layout options array
    Layout
    
    Title
    XAxis
    YAxis
    ZAxis
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = { ?graphics.Chart } )
    
    % Parent graphics object of this chart
    Parent
    
    % Current axes to plot into. Needed so that subclasses can call parent's
    % method and won't override the axes
    Axes
    
  end
  
  
  
  %% PRIVATE PROPERTIES
  properties ( Access = private )
    
    % Flag wheter the chart object is set up or not
    ChartIsSetup (1, 1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Chart(varargin)
      %% CHART
      
      
      
      % Parents' constructors
      obj@handle();
      obj@matlab.mixin.Heterogeneous();
      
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
      
      obj.Axes   = currentAxes;
      obj.Parent = parent;
      
      % Loop over the remaining arguments 
      while numel(args) > 1
        % And assign it
        obj.(args{1}) = args{2};
        % Pop off from list
        args([1,2]) = [];
      end
      
      setup(obj);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Layout(obj)
      %% GET.LAYOUT
      
      
      
      % Default value
      v = [];
      
      if isgraphics(obj.Parent, 'TiledLayout')
        v = obj.Axes.Layout;
      end
      
    end
    
    
    function v = get.Title(obj)
      %% GET.TITLE
      
      
      
      v = obj.Axes.Title;
      
    end
    
    
    function v = get.XAxis(obj)
      %% GET.XAXIS
      
      
      
      v = obj.Axes.XAxis;
      
    end
    
    
    function v = get.YAxis(obj)
      %% GET.YAXIS
      
      
      
      v = obj.Axes.YAxis;
      
    end
    
    
    function v = get.ZAxis(obj)
      %% GET.ZAXIS
      
      
      
      v = obj.Axes.ZAxis;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Layout(obj, v)
      %% SET.LAYOUT
      
      
      
      if isgraphics(obj.Parent, 'TiledLayout')
        obj.Axes.Layout = v;
        
      end
      
    end
    
  end
  
  
  
  %% FINAL PUBLIC METHODS
  methods ( Sealed )
    
    function setup(obj)
      %% SETUP
      
      
      
      % Ensure object is set up
      if ~obj.ChartIsSetup
        setupImpl(obj);
      end
      
      % Update the drawing
      update(obj);
      % Decorate drawing
      decorate(obj);
      
      % And make the associated figure visible
      set(ancestor(obj.Parent, 'figure'), 'Visible', 'on');
      
    end
    
    
    function update(obj)
      %% UPDATE
      
      
      
      % Ensure updates are only performed as long as the parent graphics object
      % exists and is valid
      if ~isempty(obj.Parent) && isvalid(obj.Parent) && ishandle(obj.Parent)
        updateImpl(obj);
        
        % Update drawing
        drawnow(obj, 'limitrate', 'nocallbacks');
        
      end
      
    end
    
    
    function decorate(obj)
      %% DECORATE
      
      
      
      % Ensure decorates are only performed as long as the parent graphics
      % object exists and is valid
      if ~isempty(obj.Parent) && isvalid(obj.Parent) && ishandle(obj.Parent)
        decorateImpl(obj);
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
