classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipse < visualization.shape.PlanarShape
  %% ELLIPSE
  %
  % ELLIPSE(RADIUS)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Radius (1, 2) double
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipse(major, minor)
      %% ELLIPSE
      
      
      
      obj@visualization.shape.PlanarShape();
      
      set( ...
          obj ...
        , 'Radius', [ major , minor ] ...
        , 'NFaces', 23 ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Ellipse(0.5, 0.5);
      
    end
    
    
    function obj = circle(r)
      %% CIRCLE
      
      
      
      obj = visualization.shape.Ellipse(r, r);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% GET.MINORRADIUS
      
      
      
      v = obj.Radius(2);
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Access = protected )
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Angle of rotation
      phi = reshape(linspace(0, 2 * pi, obj.NFaces + 1), [], 1);
      phi(end) = [];
      
      % Create unit sphere
      X = cos(phi);
      Y = sin(phi);
      
      % Adjust coordinates: scale, rotate, shift
      v = obj.Scale .* cat( ...
          2 ...
        , obj.Radius(1) * X ...
        , obj.Radius(2) * Y ...
      );
      
    end
    
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1:obj.NFaces;
      
    end
    
    
%     function canvasImpl(obj, ax, varargin)
%       %% CANVASIMPL
%       
%       
%       
%       % Create canvas
%       obj.Canvas = patch( ...
%           ax ...
%         , 'Faces', faces(obj) ...
%         , 'Vertices', vertices(obj) ...
%         , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
%         , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
%         , 'LineWidth', 1.5 ...
%       );
%       
%     end
%     
%     
%     function drawImpl(obj, varargin)
%       %% DRAWIMPL
%       
%       
%       
%       % Update canvas
%       set( ...
%           obj.Canvas ...
%         , 'Vertices', vertices(obj) ...
%       );
%       
%     end
    
  end
  
end
