classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Drawable < handle
  %% DRAWABLE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    % Graphics object of the drawable object
    Canvas (1, :)
    
  end
  
  
  
  %% MIXIN PROPERTIES
  properties ( Access = private )
    
    % Flag if graphics was initialized or not
    CanvasInitialized (1, 1) logical
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Drawable()
      %% DRAWABLE
      
      
      
      obj@handle();
      
      obj.Canvas            = gobjects(1, 0);
      obj.CanvasInitialized = false;
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed )
    
    function n = nargin(obj)
      %% NARGIN
      
      
      
      % Call implementation (returns an empty array if function not implemented
      % by child)
      n = narginImpl(obj);
      
      % Function was not explicitly implemented, so we will assume it takes no
      % additional arguments
      if isempty(n)
        n = 0;
      end
      
    end
    
    
    function canvas(obj, ax, varargin)
      %% CANVAS
      
      
      
      % Ensure we have a good axes handle
      if isempty(ax)
        ax = newplot(ax);
      end
      
      % Hold axes to add canvases to them if it's not already held
      if ~ishold(ax)
        hold(ax, 'on');
        coHold = onCleanup(@() hold(ax, 'off'));
      end
      
      % Call setup implementation
      canvasImpl(obj, ax, varargin{:});
      
      % And mark initialized
      obj.CanvasInitialized = true;
      
      % Explicitly set parent of plot
      set(obj.Canvas, 'Parent', ax);
      
    end
    
    
    function style(obj, varargin)
      %% STYLE Apply style to the drawable object
      
      
      
      styleImpl(obj, varargin{:});
      
    end
    
    
    function hp = draw(obj, varargin)
      %% DRAW
      
      
      
      % DRAW(OBJ, ___)
      narginchk(1, Inf);
      
      % Get an axes object if passed
      [ax, args] = axescheck(obj, varargin{:});
      
      % Get object
      obj = args{1};
      args(1) = [];
      
      % Get number of required input arguments
      nin = nargin(obj);
      
      % DRAW(AX, OBJ)
      % DRAW(AX, OBJ, ___)
      if ~isempty(ax)
        narginchk(1 + nin, Inf);
      
      % DRAW(OBJ)
      % DRAW(OBJ, ___)
      else
        narginchk(nin, Inf);
      end
      
      % DRAW(___)
      % HP = DRAW(___)
      nargoutchk(0, 1);
      
      % Split arguments into style arguments and required arguments
      rargs = args(1:nin);
      sargs = args((nin+1):end);
      
      % Setup graphics object if it doesn't already exist
      if ~obj.CanvasInitialized || isempty(obj.Canvas) || ~isvalid(obj.Canvas)
        % Create canvas
        canvas(obj, ax, rargs{:});
        
        % And style canvas
        style(obj, sargs{:});
        
      end
      
      % Call actual drawing implementation
      drawImpl(obj, rargs{:});
      
      % HP = DRAW(___)
      if nargout > 0
        hp = obj.Canvas;
        
      end
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL VISUALIZATION METHOD
  methods ( Abstract, Access = protected )
    
    canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
    
    drawImpl(obj, varargin)
      %% DRAWIMPL
    
  end
  
  
  
  %% INTERNAL VISUALIZATION METHODS
  methods ( Access = protected )
    
    function styleImpl(obj, varargin)
      %% STYLEIMPL
      
      
      
      % Set options passed if any
      if nargin > 1
        set(obj.Canvas, varargin{:});
        
      end
      
    end
    
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      n = [];
      
    end
    
  end
  
end
