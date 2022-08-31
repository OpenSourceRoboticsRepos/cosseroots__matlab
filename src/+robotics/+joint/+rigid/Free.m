classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Free < robotics.joint.rigid.RigidJoint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'F' ...
        , 'NQ'    , 4 + 3 ...
        , 'NQdot' , 3 + 3 ...
        , 'NQddot', 3 + 3 ...
        , 'Q0'    , robotics.state.joint(tformunit(), twistzero(), twistzero()) ...
        , 'S', [ ...
            1 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 1 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 1 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 1 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 1 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 1 ; ...
          ] ...
        , 'Sdot', [ ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
          ] ...
        , 'T', zeros(6, 0) ...
      );
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = q;
      
    end
    
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      obj.Canvas = gobjects(1, 0);
      
    end
    
    
    function drawImpl(obj, t, g, q, varargin)
      %% DRAWIMPL
      
      
      
    end
    
  end
  
end
