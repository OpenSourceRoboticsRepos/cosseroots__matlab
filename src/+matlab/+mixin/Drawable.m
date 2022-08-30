classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Drawable < handle
  %% DRAWABLE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % Graphics object of the drawable object
    Canvas (1, :) = gobjects(1, 0)
    
    % Flag if graphics was initialized or not
    CanvasInitialized (1, 1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Drawable()
      %% DRAWABLE
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed )
    
    function canvas(obj, varargin)
      %% CANVAS
      
      
      
      % Get canvas from options
      [ax, args] = axescheck(varargin{:});
      
      % New axes object held to add stuff to it
      ax = newplot(ax);
      if ~ishold(ax)
        coHold = onCleanup(@() hold(ax, 'off'));
      end
      hold(ax, 'on');
      
      % Call setup implementation
      obj.Canvas = canvasImpl(obj, ax, args{:});
      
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
      if ~obj.CanvasInitialized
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
    
    hc = canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
    
    drawImpl(obj, varargin)
      %% DRAWIMPL
    
  end
  
end
