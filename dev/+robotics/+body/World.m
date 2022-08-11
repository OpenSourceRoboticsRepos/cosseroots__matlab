classdef World < robotics.body.Body
  %% WORLD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
%     F0 (6, 1) double = zeros(6, 1);
%     
%     vF0 (6, :) double = zeros(6, 0);
    
    X0 (1, 1) struct = cosseroots.state.kinematics()
    
    vX0 (1, 1) struct = cosseroots.state.variation.kinematics()
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = World(varargin)
      %% WORLD
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.body.World.parse( ...
          robotics.body.World.inputParser() ...
        , varargin{:} ....
      );
      
      obj@robotics.body.Body(pargs);
      
      obj.X0  = args.X0;
      obj.vX0 = args.vX0;
      
    end
    
  end
  
  
  
  %% PROTECTED METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      addParameter(ip, 'X0', robotics.state.kinematics());
      addParameter(ip, 'vX0', robotics.state.variation.kinematics());
      
      ip.FunctionName    = 'robotics.body.World';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
