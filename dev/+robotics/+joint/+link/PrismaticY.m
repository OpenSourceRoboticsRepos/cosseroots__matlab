classdef PrismaticY < robotics.joint.link.Prismatic
  %% PRISMATICY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticY(varargin)
      %% PRISMATICY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.PrismaticY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Ry';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.PrismaticY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
