classdef PrismaticY < robotics.joint.rigid.Prismatic
  %% PRISMATICY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticY(varargin)
      %% PRISMATICY
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.PrismaticY.parse( ...
          robotics.joint.rigid.PrismaticY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code = 'Py';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Prismatic(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.PrismaticY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
