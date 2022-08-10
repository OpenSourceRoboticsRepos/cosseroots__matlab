classdef PrismaticX < robotics.joint.rigid.Prismatic
  %% PRISMATICX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticX(varargin)
      %% PRISMATICX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.Prismatic.parse( ...
          robotics.joint.rigid.PrismaticX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Px';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Prismatic(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.PrismaticX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
