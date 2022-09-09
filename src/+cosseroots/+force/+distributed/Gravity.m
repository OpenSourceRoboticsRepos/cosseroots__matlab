classdef Gravity < cosseroots.force.distributed.DistributedForce
  %% GRAVITY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Gravity()
      %% GRAVITY
      
      
      
      obj@cosseroots.force.distributed.DistributedForce();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods ( Access = protected )
    
    function F = valueImpl(obj, ~, s, t, k)
      %% VALUEIMPL
      %
      % F = VALUEIMPL(OBJ, BODY, S, T, K)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xS array of path coordinates.
      %
      %   T                 1xT array of time values.
      %
      %   K                 Kinematic state with fields
      %                       g       7xT
      %                       eta     6xT
      %                       etadot  6xT
      %
      % Outputs:
      %
      %   F                 6xSxT array of forces along path.
      
      
      
      % Get associated body i.e., parent
      bdy = obj.Parent;
      
      F = permute( ...
          pagemult( ...
              permute( ...
                  adg( quat2tform( tform2quat( k2tform(k) ) ) ) ...
                , [ 2 , 1 , 3 ] ...
                ) ...
              , permute( ...
                  repmat( ...
                    bdy.SpatialInertiaMatrix * bdy.Gravity ...
                  , [ 1 , numel(s) ] ...
                ) ...
              , [ 1 , 3 , 2 ] ...
            ) ...
          ) ...
        , [ 1 , 3 , 2 ] ...
      );
      
    end
    
    
    function vF = variationImpl(obj, ~, s, t, k, vk)
      %% VARIATIONIMPL
      %
      % VF = VARIATIONIMPL(OBJ, BODY, S, T, K, VK)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xS array of path coordinates.
      %
      %   T                 1xT array of times values.
      %
      %   K                 Kinematic state with fields
      %                       g       7xT
      %                       eta     6xT
      %                       etadot  6xT
      %
      %   VK                State of kinematic variation with fields
      %                       zeta    6xVxT
      %                       eta     6xVxT
      %                       etadot  6xVxT
      %
      % Outputs:
      %
      %   VF                6xVxSxT variation of force for V variations along
      %                     path.
      
      
      
      vF = pagemult( ...
            -adaty( value(obj, [], s, t, k) ) ...
          , ang2twist( twist2ang( vk2zeta(vk) ) ) ...
        );
      
    end
    
  end
  
end
