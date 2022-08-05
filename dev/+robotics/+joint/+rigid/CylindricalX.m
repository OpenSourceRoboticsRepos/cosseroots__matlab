classdef CylindricalX < robotics.joint.rigid.Cylindrical
  %% CYLINDRICALX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalX(varargin)
      %% CYLINDRICALX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.CylindricalX.parse( ...
          robotics.joint.rigid.CylindricalX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.CylindricalX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
