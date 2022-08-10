classdef ( Abstract ) Body < handle ...
    & matlab.mixin.Copyable ...
    & matlab.mixin.Heterogeneous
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
    
    % Spatial vector of direction of gravity
    GravityDirection (6, 1) double = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ];
    
    % Constant of gravity
    GravityConstant (1, 1) double = 9.81;
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent )
    
    % Global gravity vector
    Gravity
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Body(varargin)
      %% BODY
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, vargs, nargs] = robotics.body.Body.parse( ...
          robotics.body.Body.inputParser() ...
        , varargin{:} ....
      );
      
      obj@handle();
      obj@matlab.mixin.Copyable();
      obj@matlab.mixin.Heterogeneous();
      
      obj.GravityConstant  = args.GravityConstant;
      obj.GravityDirection = args.GravityDirection;
      
    end
    
  end
  
  
  
  %% STATIC PROTECTED METHODS
  methods ( Static, Access = protected )
    
    function [args, vargs, nargs] = parse(ip, varargin)
      %% PARSE
      
      
      
      narginchk(1, Inf);
      nargoutchk(0, 3);
      
      parse(ip, varargin{:});
      
      args  = ip.Results;
      vargs = ip.Unmatched;
      nargs = numel(fieldnames(args));
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      addParameter(ip, 'GravityConstant', 0.00);
      addParameter(ip, 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ]);
      
      ip.FunctionName    = 'robotics.body.Body';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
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
      
      
      
      % Ensure gravity direction is normalized
      obj.GravityDirection = gd(:) ./ norm(gd);
      
    end
    
    
    function set.Gravity(obj, g)
      %% SET.GRAVITY
      
      
      
      gc = norm(g);
      
      obj.GravityConstant  = gc;
      obj.GravityDirection = g ./ gc;
      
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
