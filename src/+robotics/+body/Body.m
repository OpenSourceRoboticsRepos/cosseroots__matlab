classdef ( Abstract ) Body < handle ...
    & matlab.mixin.SetGet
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
  
end
