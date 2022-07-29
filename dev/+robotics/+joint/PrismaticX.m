classdef PrismaticX < robotics.joint.Prismatic
  %% PRISMATICX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticX(varargin)
      %% PRISMATICX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.PrismaticX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.PrismaticX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
