classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Drawable < handle
  %% DRAWABLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Drawable()
      %% DRAWABLE
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function hp = draw(obj, varargin)
      %% DRAW
      
      
      
      % DRAW(OBJ)
      % DRAW(OBJ, ___)
      narginchk(1, Inf);
      
      % Get an axes object from the arguments passed
      [ax, args] = axescheck(obj, varargin{:});
      
      % DRAW(AX, OBJ, ___)
      if ~isempty(ax)
        narginchk(2, Inf);
      end
      
      % DRAW(___)
      % HP = DRAW(___)
      nargoutchk(0, 1);

      % Get a proper axis object
      ax = newplot(ax);

      % Check old hold status and make sure we are adding to the axes
      if ~ishold(ax)
        coHold = onCleanup(@() hold(ax, 'off'));
      end
      hold(ax, 'on');
      
      % Call the concrete drawing implementation
      hd = drawImpl(obj, ax, args{:});
      
      % HP = DRAW(___)
      if nargout > 0
        hp = hd;
      end
      
    end
    
  end
  
end
