classdef PrismaticZ < robotics.joint.Prismatic
  %% PRISMATICZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticZ(varargin)
      %% PRISMATICZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.PrismaticZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.PrismaticZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
