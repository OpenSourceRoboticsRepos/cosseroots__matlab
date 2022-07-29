classdef PrismaticY < robotics.joint.Prismatic
  %% PRISMATICY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticY(varargin)
      %% PRISMATICY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.PrismaticY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Ry';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.PrismaticY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
