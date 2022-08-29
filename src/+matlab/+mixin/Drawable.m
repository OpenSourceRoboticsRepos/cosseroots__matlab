classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Drawable < handle
  %% DRAWABLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Drawable()
      %% DRAWABLE
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed )
    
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
      
      % Ensure an active axes object
      ax = newplot(ax);

      % Check old hold status and make sure we are adding to the axes
      if ~ishold(ax)
        coRelease = onCleanup(@() hold(ax, 'off'));
      end
      hold(ax, 'on');
      
      % Call actual drawing implementation
      hp_ = drawImpl(obj, ax, args{:});
      
      % If drawing is not empty
      if ~isempty(hp_)
        % Explicitly set parent of returned graphics object to be the axes
        set(hp_, 'Parent', ax);
        
      end
      
      % HP = DRAW(___)
      if nargout > 0
        hp = hp_;
      end
      
    end
    
    
    function redraw(obj, hp, varargin)
      %% REDRAW
      
      
      
      % REDRAW(OBJ, HP)
      % REDRAW(OBJ, HP, Name, Value, ...)
      narginchk(2, Inf);
      
      % REDRAW(___)
      nargoutchk(0, 0);
      
      % Call actual drawing implementation
      redrawImpl(obj, hp, varargin{:});
      
    end
    
  end
  
  
  
  %% INTERNAL VISUALIZATION METHOD
  methods ( Abstract, Access = protected )
    
    hp = drawImpl(obj, varargin)
      %% DRAWIMPL
    
    redrawImpl(obj, hp, varargin)
      %% REDRAWIMPL
    
  end
  
end
