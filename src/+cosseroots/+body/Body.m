classdef ( Abstract ) Body < handle ...
    & matlab.mixin.Copyable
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
    
    GravityDirection (3, 1) double = [ 0.0 ; 0.0 ; -1.0 ];
    
    GravityConstant (1, 1) double = 9.81;
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent )
    
    Gravity
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Body(varargin)
      %% BODY
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      obj@handle();
      obj@matlab.mixin.Copyable();
      
      ip = cosseroots.body.Body.inputParser();
      
      parse(ip, varargin{:});
      
      obj.GravityConstant = ip.Results.GravityConstant;
      obj.GravityDirection = ip.Results.GravityDirection;
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      persistent ip_
      
      if isempty(ip_)
        ip_ = inputParser();
        addParameter(ip_, 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ]);
        addParameter(ip_, 'GravityConstant', 0.00);
        
        ip_.KeepUnmatched = true;
        ip_.FunctionName = 'cosseroots.body.Body';
      end
      
      ip = ip_;
      
    end
    
  end
  
  
  
  %% FUNCTIONS
  methods
    
    function g = gravity(obj)
      %% GRAVITY
      
      
      
      g = obj.Gravity;
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      
      s = struct();
      s.GravityConstant  = obj.GravityConstant;
      s.GravityDirection = obj.GravityDirection;
    
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Gravity(obj)
      %% GET.GRAVITY
      
      
      
      v = obj.GravityConstant * obj.GravityDirection;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.GravityDirection(obj, gd)
      %% SET.GRAVITYDIRECTION
      
      
      
      obj.GravityDirection = gd(:);
      
    end
    
    
    function set.Gravity(obj, g)
      %% SET.GRAVITY
      
      
      
      gc = norm(g);
      
      obj.GravityDirection = g ./ gc;
      obj.GravityConstant = gc;
      
    end
    
  end
  
  
  
  %% OVERRIDEN PROTECTED METHODS
  methods ( Access = protected )
    
    function cobj = copyElement(obj)
      %% COPYELEMENT
      
      
      
      cobj = copyElement@matlab.mixin.Copyable(obj);
      
    end
    
  end
  
end
