classdef PrismaticZ < robotics.joint.link.Prismatic
  %% PRISMATICZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticZ(varargin)
      %% PRISMATICZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.PrismaticZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.PrismaticZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
