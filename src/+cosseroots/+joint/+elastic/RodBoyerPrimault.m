classdef RodBoyerPrimault < cosseroots.joint.elastic.Rod
  %% RODBOYERPRIMAULT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RodBoyerPrimault(varargin)
      %% RODBOYERPRIMAULT
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = cosseroots.model2allowedstrains('inextensible', 'kirchhoff');
      
      % Geometric properties
      Length = 10.0;
      Radius = 0.01;
      VisualShape = viz.body.Circle('Radius', Radius);
      CrossSectionArea = area(VisualShape);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(VisualShape);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Inertial properties
      Density = 7800;
      HookeanMatrix = diag([ 79 , 103 , 103 , 1.64 * 1e7 , 6.34 * 1e6, 6.34 * 1e6 ]);
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj@cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
        , 'DampingMatrix'        , DampingMatrix ...
        , 'VisualShape'          , VisualShape ...
        , 'HookeanMatrix'        , HookeanMatrix ...
        , 'Length'               , Length ...
        , 'ShapeFunction'        , ShapeFunction ...
        , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
        , varargin{:} ...
      );
      
    end
    
  end
  
end
