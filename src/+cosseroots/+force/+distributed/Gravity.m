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
  methods
    
    function F = value(obj, bdy, s, t, x)
      %% VALUE
      %
      % F = VALUE(OBJ, BODY, S, T, X)
      %
      % Inputs:
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xN array of path coordinates.
      %
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      % Outputs:
      %
      %   F                 6xN array of forces along path.
      
      
      
      F = permute( ...
          pagemult( ...
              permute( ...
                  adg(quat2tform(tform2quat(k2tform(x)))) ...
                , [2, 1, 3] ...
                ) ...
              , permute( ...
                  repmat( ...
                    bdy.SpatialInertiaMatrix * bdy.Gravity ...
                  , [1, numel(s)] ...
                ) ...
              , [1, 3, 2] ...
            ) ...
          ) ...
        , [1, 3, 2] ...
      );
      
    end
    
    
    function vF = variation(obj, bdy, s, t, x, vx)
      %% VARIATION
      %
      % VF = VARIATION(OBJ, BODY, S, T, X, VX)
      %
      %   OBJ               Force object.
      %
      %   BODY              Body object.
      % 
      %   S                 1xN array of path coordinates.
      %
      %   T                 Scalar time.
      %
      %   X                 Kinematic state with fields
      %                       g       7x1
      %                       eta     6x1
      %                       etadot  6x1
      %
      %   VX                State of kinematic variation with fields
      %                       zeta    6xV
      %                       eta     6xV
      %                       etadot  6xV
      %
      % Outputs:
      %
      %   VF                6xVxN variation of force for V variations along
      %                     path.
      
      
      
      vF = -1 * pagemult( ...
          adaty( value(obj, bdy, s, t, x) ) ...
        , ang2twist( twist2ang( vk2zeta(vx) ) ) ...
      );
      
    end
    
  end
  
end
