classdef CylindricalY < robotics.joint.Cylindrical
  %% CYLINDRICALY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalY(varargin)
      %% CYLINDRICALY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.CylindricalY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Cy';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Cylindrical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.CylindricalY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
