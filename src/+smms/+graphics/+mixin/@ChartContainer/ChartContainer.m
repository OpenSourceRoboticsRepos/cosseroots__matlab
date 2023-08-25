classdef ChartContainer < handle ...
    & matlab.mixin.Heterogeneous ...
    & matlab.mixin.SetGet
  %% CHART
  
  
  
  %% PUBLIC TRANSIENT PROPERTIES
  properties ( Transient , NonCopyable )
    
    % Child objects as drawn by the chart container, can be any
    % SMMS.GRAPHICS.*CHART object
    Children (:, 1) = gobjects(0, 1)
    
    % User data field
    UserData = []
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Tiled chart layout options array
    Layout
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = { ?graphics.Chart } )
    
    % Parent graphics object of this chart
    Parent
    
    % Tiled layout this container creates
    ContainerLayout
    
  end
  
  
  
  %% PRIVATE PROPERTIES
  properties ( Access = private )
    
    % Flag wheter the chart object is set up or not
    ContainerIsSetup (1, 1) logical = false
    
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
    
    function obj = ChartContainer(varargin)
      %% CHARTCONTAINER
      
      
      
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
      
      % Set parent and the container layout
      obj.Parent      = parent;
      obj.ContainerLayout = tiledlayout(obj.Parent, 'flow');
      
      % Set properties from user-defined arguments
      if numel(args) > 1
        set(obj, args(1:2:end), args(2:2:end));
      end
      
      % And setup chart object
      setup(obj);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Layout(obj)
      %% GET.LAYOUT
      
      
      
      v = obj.ContainerLayout.Layout;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Layout(obj, v)
      %% SET.LAYOUT
      
      
      
      obj.ContainerLayout.Layout = v;
      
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
      if ~obj.ContainerIsSetup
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
        if ~isempty(obj_.ContainerLayout) && isvalid(obj_.ContainerLayout) && ishghandle(obj_.ContainerLayout) ...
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
      if ~isempty(obj.ContainerLayout) && isvalid(obj.ContainerLayout) && ishghandle(obj.ContainerLayout) ...
          && ~isempty(obj.Parent) && isvalid(obj.Parent) && ishandle(obj.Parent)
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
    
    
    function h = getLayout(obj)
      %% GETLAYOUT
      
      
      
      h = obj.ContainerLayout;
      
    end
    
  end
  
end


function [parent, currentLayout, nextplot] = prepareParent(parent, hasParent, showInteractionInfoPanel)
%% PREPAREPARENT



nextplot = [];
% Some parent object was provided...
if hasParent
  % Handle scalar cases only
  if isscalar(parent)
    % If it is a figure object, create a new tiled layout
    if isgraphics(parent, 'Figure')
      currentLayout = tiledlayout(parent, 'flow');
      
    % If it is a TiledLayout object, get a new axes inside this one
    elseif isgraphics(parent, 'TiledLayout')
      currentLayout = parent;
      
    end
  
  % Case of non-scalar parent objects
  else
    throwAsCaller(MException(message('MATLAB:graphics:axescheck:NonScalarHandle')));
    
  end
  
% No parent object was provided at all
else
  showInteractionInfoPanel = showInteractionInfoPanel && isempty(get(groot(), 'CurrentFigure'));
  currentLayout = tiledlayout('flow');
  parent        = currentLayout.Parent;
    
  if showInteractionInfoPanel
    matlab.graphics.internal.InteractionInfoPanel.maybeShow(parent);
  end
  
end


end
