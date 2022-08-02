classdef CylindricalX < robotics.joint.Cylindrical
  %% CYLINDRICALX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalX(varargin)
      %% CYLINDRICALX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.CylindricalX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.CylindricalX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
