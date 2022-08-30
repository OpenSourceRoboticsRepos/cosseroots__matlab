classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Fixed < robotics.joint.rigid.RigidJoint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'X' ...
        , 'NQ'    , 0 + 0 ...
        , 'NQdot' , 0 + 0 ...
        , 'NQddot', 0 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(0, 1), zeros(0, 1), zeros(0, 1)) ...
      );
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tform(obj, q)
      %% TFORMIMPL
      
      
      
      g = tformunit();
      
    end
    
    
    function hc = canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      hc = gobjects(1, 0);
      
    end
    
    
    function drawImpl(obj, g, q, varargin)
      %% DRAWIMPL
      
      
      
    end
    
  end
  
end
