classdef ChartContainer < handle ...
    & matlab.mixin.Heterogeneous
  %% CHARTCONTAINER
  
  
  
  %% PUBLIC TRANSIENT PROPERTIES
  properties ( Transient , NonCopyable )
    
    % Child objects as drawn by the chart container. This can be an array of
    % axes, a TiledChartLayout, another ChartContainer, or an array of graphics
    % objects
    Children (:, 1) = []
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = { ?graphics.ChartContainer } )
    
    % Parent graphics object of this chart container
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
    
    function obj = ChartContainer(varargin)
      %% CHARTCONTAINER
      
      
      
      % Parent constructor
      obj@handle();
      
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
      import matlab.graphics.chart.internal.inputparsingutils.prepareAxes
      
      % Check for first argument parent.
      throwForInvalid = true;
      supportDoubleAxesHandle = true;
      [parent, args] = peelFirstArgParent(varargin, throwForInvalid, supportDoubleAxesHandle);
      % Check for any parent given the currently processed input data
      [parent, hasParent] = getParent(parent, args, 2);
      % And find a parent object
      [parent, ancestorAxes, nextplot] = prepareAxes(parent, hasParent, true);
      
      obj.Axes   = parent;
      obj.Parent = obj.Axes.Parent;
      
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
        
      end
      
    end
    
    
    function decorate(obj)
      %% DECORATE
      
      
      
      decorateImpl(obj);
      
    end
    
    
    function drawnow(obj, varargin)
      %% DRAWNOW
      
      
      
      % DRAWNOW(OBJ)
      % DRAWNOW(OBJ, ...)
      narginchk(1, Inf);
      
      % DRAWNOW(___)
      nargoutchk(0, 0);
      
      
      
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
      
      
      
      % The `PARENT` property is an axes object
      h = obj.Axes;
      
    end
    
    
    function h = getLayout(obj)
      %% GETLAYOUT
      
      
      
      h = findobj(obj.Parent, 'Type', 'TiledLayout');
      
      if isempty(h)
        h = tiledlayout(obj.Parent, 'flow');
        
%       else
%         delete(h.Children);
%         
      end
      
    end
    
  end
  
end
