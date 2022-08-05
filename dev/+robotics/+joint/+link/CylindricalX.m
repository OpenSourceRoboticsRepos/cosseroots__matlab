classdef CylindricalX < robotics.joint.link.Cylindrical
  %% CYLINDRICALX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalX(varargin)
      %% CYLINDRICALX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.CylindricalX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.CylindricalX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
