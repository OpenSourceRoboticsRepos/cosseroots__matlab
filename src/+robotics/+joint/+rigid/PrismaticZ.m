classdef PrismaticZ < robotics.joint.rigid.Prismatic
  %% PRISMATICZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticZ(varargin)
      %% PRISMATICZ
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.PrismaticZ.parse( ...
          robotics.joint.rigid.PrismaticZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code = 'Pz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Prismatic(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.PrismaticZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
