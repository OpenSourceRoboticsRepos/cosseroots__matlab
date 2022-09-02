classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Prismatic < visualization.shape.joint.Joint
  %% PRISMATIC
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic()
      %% PRISMATIC
      
      
      
      obj@visualization.shape.joint.Joint();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj, q)
      %% FACESIMPL
      
      
      
      f = [ ...
        1 , 2 , 3 , 4 ; ...
        1 , 2 , 6 , 5 ; ...
        2 , 3 , 7 , 6 ; ...
        3 , 4 , 8 , 7 ; ...
        4 , 1 , 5 , 8 ; ...
        5 , 6 , 7 , 8 ; ...
      ];
      
    end
    
    
    function v = verticesImpl(obj, q)
      %% VERTICESIMPL
      
      
      
      % Joint object
      j = obj.Parent;
      
      % Vertices of a unit cuboid on the XY-plane directed towards +Zs
      v = [ ...
        -0.5 , +0.5 ,  0 ; ...
        +0.5 , +0.5 ,  0 ; ...
        +0.5 , -0.5 ,  0 ; ...
        -0.5 , -0.5 ,  0 ; ...
        -0.5 , +0.5 , +1 ; ...
        +0.5 , +0.5 , +1 ; ...
        +0.5 , -0.5 , +1 ; ...
        -0.5 , -0.5 , +1 ; ...
      ];
      
      % Joint value
      q_ = q(1,1);
      
      % Dimensions of joint
      dims = [ 0.15 , 0.15 , 1.0 ];
      
      %%% Vertices of shaft
      % Scale to size and stretch to length
      v = v .* repmat(dims + [ 1 , 1 , q_ ], 8, 1);
      
      % Shift coordinates so that they lie in the right axis of the joint
      v = circshift(v, find(j.Axis), 2);
      
    end
    
  end
  
end
