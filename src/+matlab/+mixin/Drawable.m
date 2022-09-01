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
      
    end
    
    
    function hp = draw(obj, varargin)
      %% DRAW
      
      
      
      % DRAW(OBJ)
      % DRAW(OBJ, Name, Value, ...)
      narginchk(1, Inf);
      
      % Get an axes object if passed
      [ax, args] = axescheck(obj, varargin{:});
      
      % DRAW(AX, ___)
      if ~isempty(ax)
        narginchk(2, Inf);
      end
      
      % Pop object off of the arguments
      obj = args{1};
      args(1) = [];
      
      % DRAW(___)
      % HP = DRAW(___)
      nargoutchk(0, 1);
      
      % Setup graphics object if it doesn't already exist
      if ~obj.CanvasInitialized || ~isvalid(obj.Canvas)
        % Create canvas
        canvas(obj, ax, args{:});
      end
      
      % Call actual drawing implementation
      drawImpl(obj, args{:});
      
      % HP = DRAW(___)
      if nargout > 0
        hp = obj.Canvas;
      end
      
    end
    
  end
  
  
  
  %% INTERNAL VISUALIZATION METHOD
  methods ( Abstract, Access = protected )
    
    canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
    
    drawImpl(obj, varargin)
      %% DRAWIMPL
    
  end
  
end
