classdef HelicalY < robotics.joint.rigid.Helical
  %% HELICALY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalY(varargin)
      %% HELICALY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.HelicalY.parse( ...
          robotics.joint.rigid.HelicalY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Hy';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Helical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.HelicalY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
