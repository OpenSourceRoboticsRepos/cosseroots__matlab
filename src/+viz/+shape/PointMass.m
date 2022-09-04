classdef PointMass < viz.body.Shape ...
    & viz.body.Faceted ...
    & viz.body.Spatial ...
    & geometry.PointMass
  %% CYLINDRICALTUBE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PointMass(varargin)
      %% POINTMASS
      
      
      
      % Construct object
      obj@viz.body.Shape();
      obj@viz.body.Faceted();
      obj@viz.body.Spatial();
      obj@geometry.PointMass();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      
      end
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1;
    
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      v = zeros(1, 3);
    
    end
    
    
    function s = defaultstyleImpl(obj)
      %% DEFAULTSTYLEIMPL
      
      
      s = [ ...
        defaultstyleImpl@viz.body.Shape(obj) ...
        , { ...
           'Marker'          , 'o' ...
          , 'MarkerSize'      , 12 ...
          , 'MarkerFaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
          , 'MarkerEdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
        } ...
      ];
      
    end
    
  end
  
end
