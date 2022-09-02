classdef ( Abstract ) Body < handle ...
    & matlab.mixin.SetGet ...
    & matlab.mixin.Drawable
  %% BODY
  %
  % BODY(NAME, VALUE, ...)
  %
  % Name/value input arguments
  %
  %   GravityConstant
  %
  %   GravityDirection
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Global gravity vector
    Gravity (6, 1) double
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent , Hidden )
    
    % Spatial vector of direction of gravity
    GravityDirection (6, 1) double
    
    % Constant of gravity
    GravityConstant (1, 1) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Visual shape object
    VisualShape (1, :)
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Body(varargin)
      %% BODY
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      obj@matlab.mixin.Drawable();
      
      % Set defaults
      set( ...
          obj ...
        , 'Gravity', 0.0 * [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'VisualShape', [] ...
      );
      
      % Set user-provided values
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.GravityDirection(obj)
      %% GET.GRAVITYDIRECTION
      
      
      
      gc = obj.GravityConstant;
      
      if ~isclose(gc, 0)
        v = obj.Gravity ./ gc;
        
      else
        v = zeros(6, 1);
        
      end
      
    end
    
    
    function v = get.GravityConstant(obj)
      %% GET.GRAVITYCONSTANT
      
      
      
      v = norm(obj.Gravity);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.GravityDirection(obj, gd)
      %% SET.GRAVITYDIRECTION
      
      
      
      % Ensure gravity direction is normalized
      obj.Gravity = obj.GravityConstant .* ( gd ./ norm(gd) );
      
    end
    
    
    function set.GravityConstant(obj, gc)
      %% SET.GRAVITYCONSTANT
      
      
      
      obj.Gravity = gc .* obj.GravityDirection;
      
    end
    
    
    function set.VisualShape(obj, vs)
      %% SET.VISUALSHAPE
      
      
      
      % Store visual shape
      if ~isempty(vs)
        vs.Parent = obj;
      end
      
      obj.VisualShape = vs;
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      n = 2;
      
    end
    
    
    function canvasImpl(obj, ax, t, g)
      %% CANVASIMPL
      
      
      
      % If body has a visual shape defined
      if ~isempty(obj.VisualShape)
        % Create a transformation group for the visual shape
        obj.Canvas = hgtransform(ax);
        
        % Set up the visual shape's canvas
        canvas(obj.VisualShape, ax);
        
        % Update the visual shape's parent
        set(obj.VisualShape.Canvas, 'Parent', obj.Canvas);
        
      end
      
    end
    
    
    function drawImpl(obj, t, g)
      %% DRAWIMPL
      %
      % DRAWIMPL(OBJ, T, G)
      
      
      
      % If body has a visual shape defined
      if ~isempty(obj.Canvas)
        % Change transformation of the shape to be at the given coordinates
        set(obj.Canvas, 'Matrix', tform2tmat(g));
        
      end
      
    end
    
    
    function styleImpl(obj, varargin)
      %% STYLEIMPL
      
      
      
      % Set style on the underlying canvas
      if nargin > 1
        set(obj.VisualShape.Canvas, varargin{:});
      end
      
    end
    
  end
  
end
