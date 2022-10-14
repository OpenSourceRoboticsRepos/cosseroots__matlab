classdef SMMS < smms.internal.InternalAccess
  %% SMMS
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Gravity = [ 0 ; 0 ; -1 ];
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    HomePosition
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Number of bodies in tree
    NumBody (1, 1) double
    
    % Ground object
    Ground (1, 1)
    
    % Cell arrays of all bodies and joints
    Body  (1, :) cell
    Joint (1, :) cell
    
    % Total position and velocity number of tree
    PositionNumber (1, 1) double
    VelocityNumber (1, 1) double
    
    % Map of position indices of each body (row === body)
    PositionMap (:, 2) double
    
    % Map of velocity/acceleration indices of each body (row === body)
    VelocityMap (:, 2) double
    
    % Map of body index to f index
    Parent   (1, :) double
    % Map of parent index to child indices
    Children (1, :) cell
    
  end
  
  
  
  %% Internal properties
  properties ( Access = protected )
    
    % Array of each joint's predecessor
    Predecessor (1, :) double
    
    % Array of each joint's successors i.e., its' associated body
    Successor   (1, :) double
    
    % Forward kinematics block
    FKB
    
    % Inverse dynamics block
    IDB
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    IsSetup (1, 1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SMMS()
      %% SMMS
      
      
      
      obj@smms.internal.InternalAccess();
      
      obj.Ground = Ground();
      
    end
    
  end
  
  
  
  %% TREE MANIPULATION METHODS
  methods ( Sealed )
    
    function addBody(obj, body, parent)
      %% ADDBODY
      
      
      
      % Parent given as object handle, so extract its name
      if isa(parent, 'RigidBody')
        pname = parent.Name;
      
      % Parent given either as char or integer
      else
        pname = parent;
        
      end
      
      % Parent given as char
      if ischar(pname)
        % Find parent index
        pid = findBodyByName(obj, pname);
      
      % Otherwise, keep value directly
      else
        pid = pname;
        
      end
      
      % Check if parent found
      if pid < 0
        error('SMMS:ADDBODY:BodyNotFound', 'No body found with name %s.', pname);
      end
      
      % Place body into array of bodies
      bid = obj.NumBody + 1;
      obj.Body{bid}  = body;
      obj.Joint{bid} = body.Joint;
      
      % Update indices
      obj.Predecessor(bid) = pid;
      obj.Successor(bid)   = bid;
      
      % Create new maps
      obj.PositionMap(bid,:) = obj.PositionNumber + [ 1 , body.Joint.PositionNumber ];
      obj.VelocityMap(bid,:) = obj.VelocityNumber + [ 1 , body.Joint.VelocityNumber ];
      
      % And update counters
      obj.PositionNumber = obj.PositionNumber + body.Joint.PositionNumber;
      obj.VelocityNumber = obj.VelocityNumber + body.Joint.VelocityNumber;
      obj.NumBody = obj.NumBody + 1;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.HomePosition(obj, v)
      %% SET.HOMEPOSITION
      
      
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % Only process if body has DoF
        if obj.Body{ib}.Joint.PositionNumber > 0
          obj.Body{ib}.Joint.HomePosition = v(pb(1):pb(2));
          
        end
        
      end
      
    end
    
    
    function set.Gravity(obj, v)
      %% SET.GRAVITY
      
      
      
      obj.Gravity = v(:);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function q = get.HomePosition(obj)
      %% GET.HOMEPOSITION
      
      
      
      % Initialize array
      q = zeros(obj.PositionNumber, 1);
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % Only process if body has DoF
        if obj.Body{ib}.Joint.PositionNumber > 0
          pb = obj.PositionMap(ib,:);
          q(pb(1):pb(2)) = obj.Body{ib}.Joint.HomePosition;
          
        end
        
      end
      
    end
    
  end
  
  
  
  %% SEALED METHODS
  methods ( Sealed )
    
    function setup(obj)
      %% SETUP
      
      
      
      if ~obj.IsSetup
        % Create "parent" and "children" arrays
        p = zeros(1, obj.NumBody);
        c = cell(1, obj.NumBody);
        
        % Loop over each joint
        for ij = 1:obj.NumBody
          % Set up each joint
          setup(obj.Joint{ij});
          
          % Set its parent index
          p(ij) = obj.Predecessor(ij);
          % Set its children indices
          c{ij} = find(obj.Predecessor == ij);
          
        end
        
        % Assign parent and children lists
        obj.Parent   = p;
        obj.Children = c;
        
        % Create all internal algorithm blocks
        obj.FKB = ForwardKinematicsBlock(obj);
        obj.IDB = InverseDynamicsBlock(obj);
        
        % Call tree-specific setup
        setupImpl(obj);
        
        % And mark as set-up
        obj.IsSetup = true;
        
      end
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      % Loop over each joint
      for ij = 1:obj.NumBody
        % Reset each joint
        reset(obj.Joint{ij});
        
      end
      
      % Call tree-specific reset
      resetImpl(obj);
      
      % And mark as no longer set-up
      obj.IsSetup = false;
      
    end
    
    
    function Fb = externalForce(obj, bodyname, wrench, q)
      %% EXTERNALFORCE
      
      
      
      bid = findBodyByName(obj, bodyname);
      
      if bid < 0
        error('Body not found');
      end
      
      % Transformation from body to world coordinates
      X = eye(6, 6);
      
      % If a configuration was given
      if nargin > 3
        % Reconstruct each body's coordinates
        T = forward(obj, q);
        
        % Then calculate the adjoint transformation i -> 0 of the force
        X = Ad(tform2inv(T(:,:,bid)));
        
      end
      
      % Initialize outputs
      Fb = zeros(6, obj.NumBody);
      
      % And calculate force on the body
      Fb(:,bid) = permute( ...
            pagemult( ...
                permute( ...
                    X ...
                  , [2, 1, 3] ...
                ) ...
              , permute( ...
                  wrench ...
                , [1, 3, 2] ...
              ) ...
            ) ...
          , [1, 3, 2] ...
        );
      
    end
    
    
    function [T, eta, etadot] = forward(obj, q, qdot, qddot)
      %% FORWARD
      
      
      
      narginchk(2, 4);
      
      nargoutchk(0, 3);
      
      setup(obj);
      
      if nargin < 3 || isempty(qdot)
        qdot = zeros(obj.VelocityNumber, 1);
      end
      
      if nargin < 4 || isempty(qddot)
        qddot = zeros(obj.VelocityNumber, 1);
      end
      
      % Step through the Forward Kinematics block
      [T_, eta, etadot] = step(obj.FKB, q, qdot, qddot);
      
      % Stack transformation matrices of bodies along the third dimension
      T = cat(3, T_{:});
      
    end
    
    
    function tau = inverseDynamics(obj, q, qdot, qddot, Fext)
      %% INVERSEDYNAMICS
      
      
      
      narginchk(2, 5);
      
      nargoutchk(0, 1);
      
      setup(obj);
      
      if nargin < 3 || isempty(qdot)
        qdot = zeros(obj.VelocityNumber, 1);
      end
      
      if nargin < 4 || isempty(qddot)
        qddot = zeros(obj.VelocityNumber, 1);
      end
      
      if nargin < 5 || isempty(Fext)
        Fext = zeros(6, obj.NumBody);
      end
      
      % Step through the Forward Kinematics block
      tau = step(obj.IDB, q, qdot, qddot, Fext);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function setupImpl(~)
      %% SETUPIMPL
      
      
      
    end
    
    
    function resetImpl(~)
      %% RESETIMPL
      
      
      
    end
    
    
    function bid = findBodyByHandle(obj, parent)
      %% FINDBODYBYHANDLE
      
      
      
      bid = findBodyByName(obj, parent.Name);
      
    end
    
    
    function bid = findBodyByName(obj, bname)
      %% FINDBODYBYNANE
      
      
      
      % Default output: not found
      bid = -1;
      
      % Check if base is requested
      if strcmp(obj.Ground.Name, bname)
        bid = 0;
        return
      end
      
      % Loop over each body
      for ib = 1:obj.NumBody
        % If names match
        if strcmp(obj.Body{ib}.Name, bname)
          % Break out of loop
          bid = ib;
          break;
          
        end
        
      end
      
    end
    
  end
  
end
