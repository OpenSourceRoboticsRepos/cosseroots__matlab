classdef ChartContainer < handle
  %% CHARTCONTAINER
  
  
  
  %% PUBLIC TRANSIENT PROPERTIES
  properties ( Transient , NonCopyable )
    
    % Child objects as drawn by the chart container. This can be an array of
    % axes, a TiledChartLayout, another ChartContainer, or an array of graphics
    % objects
    Children (:,1) = []
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = { ?graphics.ChartContainer } )
    
    % Parent graphics object of this chart container
    Parent
    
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
      pl(~strcmp({ pl.SetAccess }, 'public') | [ pl.Transient ] | [ pl.NonCopyable ] | [ pl.Hidden ]) = [];
      np = numel(pl);
      nin = 2 * np;
      narginchk(nin, Inf);
      
      % With more than NIN arguments, let's look at the first one
      if nargin > nin
        % If the first argument isn't a char, then it is a parent graphics
        % object
        % GRAPHICS.CHARTCONTAINER(PARENT, Name, Value, ...)
        if ~ischar(varargin{1})
          obj.Parent = varargin{1};
          varargin(1) = [];
        
        % GRAPHICS.CHARTCONTAINER(Name, Value, ..., 'Parent', h, ...)
        else
          ind = find(strcmpi(varargin(1:2:end), 'parent'), 1, 'first');
          if ~isempty(ind)
            narginchk(nin + 2, Inf);
            obj.Parent = varargin{ind + 1};
            % Strip from arguments
            varargin([ind, ind+1]) = [];
          end
          
        end
        
      end
      
      args = varargin;
      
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
      
      % And make the associated figure visible
      set(ancestor(obj.Parent, 'figure'), 'Visible', 'on');
      
    end
    
    
    function update(obj)
      %% UPDATE
      
      
      
      % Loop over all given objects in case there are more than one
      for iobj = 1:numel(obj)
        updateImpl(obj(iobj));
        
      end
      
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
    
    
    function h = getAxes(obj)
      %% GETAXES
      
      
      
      if isempty(obj.Parent)
        obj.Parent = gcf();
      end
      
      switch class(obj.Parent)
        case 'matlab.ui.Figure'
          h = axes(obj.Parent);
          
        case 'matlab.graphics.layout.TiledChartLayout'
          h = nexttile(obj.Parent);
          
        case 'matlab.graphics.axis.Axes'
          h = obj.Parent;
          
      end
      
    end
    
    
    function h = getLayout(obj)
      %% GETLAYOUT
      
      
      
      reseth = false;
      
      if isempty(obj.Parent)
        obj.Parent = gcf();
        reseth = true;
      end
      
      h = findobj(obj.Parent, 'Type', 'TiledLayout');
      
      if isempty(h)
        h = tiledlayout(obj.Parent, 'flow');
        
      elseif reseth
        delete(h.Children);
        
      end
      
    end
    
  end
  
end
