classdef SMMS < smms.internal.Base ...
    & smms.internal.Named ...
    & smms.mixin.Animatable
  %% SMMS
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Global vector of gravity
    Gravity (3, 1) double = [ 0 ; 0 ; -1 ];
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Vector of all joints' home positions
    HomePosition (:, 1) double
    
  end
  
  
  
  %% READ-ONLY PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    FloatingBase (1, 1) logical
    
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
    
    % Map of body index to parent index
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
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SMMS(varargin)
      %% SMMS
      
      
      
      obj@smms.internal.Base();
      obj@smms.internal.Named();
      obj@smms.mixin.Animatable();
      
      obj.Ground = Ground();
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% TREE MANIPULATION METHODS
  methods ( Sealed )
    
    function addBody(obj, body, parent)
      %% ADDBODY
      %
      % ADDBODY(OBJ, BODY)
      %
      % ADDBODY(OBJ, BODY, PARENT)
      
      
      
      % ADDBODY(OBJ, BODY)
      % ADDBODY(OBJ, BODY, PARENT)
      narginchk(2, 3);
      
      % ADDBODY(___)
      nargoutchk(0, 0);
      
      % ADDBODY(OBJ, BODY)
      if nargin < 3 || isempty(parent)
        parent = obj.Ground;
      end
      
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
      
      % Set parent of body to the correct parent object handle
      if pid == 0
        pbody = obj.Ground;
      else
        pbody = obj.Body{pid};
      end
      body.Parent    = pbody;
      
      % Place body into array of bodies
      bid = obj.NumBody + 1;
      obj.Body{bid}  = body;
      obj.Joint{bid} = body.Joint;
      
      % Update indices
      obj.Predecessor(bid) = pid;
      obj.Successor(bid)   = bid;
      
      % Update counter
      obj.NumBody = obj.NumBody + 1;
      
    end
    
    
    function q = configurationHome(obj)
      %% CONFIGURATIONHOME
      %
      % CONFIGURATIONHOME(OBJ)
      
      
      
      % CONFIGURATIONHOME(OBJ)
      narginchk(1, 1);
      
      % CONFIGURATIONHOME(___)
      % Q = CONFIGURATIONHOME(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      q = zeros(obj.PositionNumber, 1);
      
      for ib = 1:obj.NumBody
        a = obj.PositionMap(ib,:);
        q(a(1):a(2)) = configurationHome(obj.Joint{ib});
      end
      
    end
    
    
    function q = configurationRand(obj)
      %% CONFIGURATIONRAND
      %
      % CONFIGURATIONRAND(OBJ)
      
      
      
      % CONFIGURATIONRAND(OBJ)
      narginchk(1, 1);
      
      % CONFIGURATIONRAND(___)
      % Q = CONFIGURATIONRAND(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      q = zeros(obj.PositionNumber, 1);
      
      for ib = 1:obj.NumBody
        a = obj.PositionMap(ib,:);
        q(a(1):a(2)) = configurationRand(obj.Joint{ib});
      end
      
    end
    
    
    function q = configurationRandn(obj)
      %% CONFIGURATIONRANDN
      %
      % CONFIGURATIONRANDN(OBJ)
      
      
      
      % CONFIGURATIONRANDN(OBJ)
      narginchk(1, 1);
      
      % CONFIGURATIONRANDN(___)
      % Q = CONFIGURATIONRANDN(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      q = zeros(obj.PositionNumber, 1);
      
      for ib = 1:obj.NumBody
        a = obj.PositionMap(ib,:);
        q(a(1):a(2)) = configurationRandn(obj.Joint{ib});
      end
      
    end
    
  end
  
  
  
  %% CONCRETE MIXIN METHODS
  methods ( Sealed , Access = protected )
    
    function h = drawImpl(obj, ax, q, varargin)
      %% DRAWIMPL
      
      
      
      prepareObjectForUse(obj);
      
      % Group for the whole model
      h = hggroup(ax, 'Tag', 'SMMS');
      
      % Group for bodies and joints
      hb = hggroup(ax, 'Parent', h, 'Tag', 'Body');
      hj = hggroup(ax, 'Parent', h, 'Tag', 'Joint');
      
      % Number of bodies/joints
      nb = obj.NumBody;
      pm = obj.PositionMap;
      
      % Reconstruct states of each joint
      T = forwardRNEA(obj, q);
      % Displacement of each body
      Tb = zeros(size(T));
      
      % Loop over each body and plot it
      for ib = 1:nb
        % Get parent of object
        pid = obj.Parent(ib);
        
        % Get location of parent object to draw joint at correct location
        if pid > 0
          Tp = T(:,:,pid);
          
        % No parent, so aligned with ground
        else
          Tp = obj.Ground.T;
          
        end
        
        % Get body and joint object
        bdy = obj.Body{ib};
        jnt = obj.Joint{ib};
        
        % Draw joint of body at its parent's position
        hj_ = draw(jnt, ax, q(pm(ib,1):pm(ib,2)));
        hjt = hgtransform( ...
            ax ...
          , 'Parent', hj ...
          , 'Tag'   , sprintf('Joint%d_Transform', ib) ...
          , 'Matrix', tformmul(Tp, jnt.JointToParentTransform) ...
        );
        set(hj_, 'Parent', hjt);
        
        % Draw body at the given position
        Tb(:,:,ib) = tformmul(T(:,:,ib), jnt.BodyToJointTransform);
        hb_ = draw(bdy, ax);
        hbt = hgtransform( ...
            ax ...
          , 'Parent', hb ...
          , 'Tag'   , sprintf('Body%d_Transform', ib) ...
          , 'Matrix', Tb(:,:,ib) ...
        );
        set(hb_, 'Parent', hbt);
        
      end
      
    end
    
    
    function redrawImpl(obj, h, q, varargin)
      %% REDRAWIMPL
      
      
      
      % Group for bodies and joints
      hb = findobj(h, 'Tag', 'Body');
      hj = findobj(h, 'Tag', 'Joint');
      
      % Number of bodies/joints
      nb = obj.NumBody;
      pm = obj.PositionMap;
      
      % Reconstruct displacement of each joint
      T = forwardRNEA(obj, q);
      % Displacement of each body
      Tb = zeros(size(T));
      
      % Loop over each body and plot it
      for ib = 1:nb
        % Get parent of object
        pid = obj.Parent(ib);
        
        % Get location of parent object to draw joint at correct location
        if pid > 0
          Tp = T(:,:,pid);
          
        % No parent, so aligned with ground
        else
          Tp = obj.Ground.T;
          
        end
        
        bdy = obj.Body{ib};
        jnt = obj.Joint{ib};
        
        % Draw joint of body at its parent's position
        redraw(jnt, findobj(hj, 'Tag', jnt.Name), q(pm(ib,1):pm(ib,2)));
        set( ...
            findobj(hj, 'Tag', sprintf('Joint%d_Transform', ib)) ...
          , 'Matrix', tformmul(Tp, jnt.JointToParentTransform) ...
        );
        
        % Draw body at the given position
        Tb(:,:,ib) = tformmul(T(:,:,ib), jnt.BodyToJointTransform);
        redraw(bdy, findobj(hb, 'Tag', bdy.Name));
        set( ...
            findobj(hb, 'Tag', sprintf('Body%d_Transform', ib)) ...
          , 'Matrix', Tb(:,:,ib) ...
        );
        
      end
      
    end
    
    
    function decorateImpl(~, ax)
      %% DECORATEIMPL
      
      
      
      viz.beautify(ax);
      pbaspect([ 1 , 1 , 1 ]);
      daspect([ 1 , 1 , 1 ]);
      view(ax, [ 40 , 10 ]);
      rotate3d('on');
      
    end
    
    
    function n = drawNarginImpl(obj)
      %% DRAWNARGINIMPL
      
      
      
      % DRAW(OBJ, Q)
      n = 1;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.HomePosition(obj, v)
      %% SET.HOMEPOSITION
      
      
      
      % Loop over each body
      for ib = 1:obj.NumBody
        pb = obj.PositionMap(ib,:);
        % Only process if body has DoF
        if obj.Joint{ib}.PositionNumber > 0
          obj.Joint{ib}.HomePosition = v(pb(1):pb(2));
          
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
      
      
      
      prepareObjectForUse(obj);
      
      % Initialize array
      q = zeros(obj.PositionNumber, 1);
      
      % Loop over each body
      for ib = 1:obj.NumBody
        a = obj.PositionMap(ib,:);
        q(a(1):a(2)) = obj.Joint{ib}.HomePosition;
        
      end
      
    end
    
    
    function f = get.FloatingBase(obj)
      %% GET.FLOATINGBASE
      
      
      
      % If there are more than one joint and the first joint is a free-joint,
      % then the SMMS is a floating-base system
      f = numel(obj.Joint) > 0 && isa(obj.Joint{1}, 'FreeJoint');
      
    end
    
  end
  
  
  
  %% SEALED METHODS
  methods ( Sealed )
    
    function T = transformBetween(obj, conf, bodyName1, bodyName2)
      %% TRANSFORMBETWEEN
      
      
      % TRANSFORMBETWEEN(OBJ, CONF, BODYNAME)
      if nargin < 4 || isempty(bodyName2)
        bodyName2 = 'ground';
      end
      
      % Calculate the forward kinematics to obtain poses for each body
      Ttree = forwardRNEA(obj, conf);
      
      % Find index of first body
      bid1 = findBodyByName(obj, bodyName1);
      % Ground
      if bid1 == 0
        T1 = tformzeros();
        
      % A named body
      else
        T1 = Ttree(:,:,bid1);
        
      end
      
      % Find index of second body
      bid2 = findBodyByName(obj, bodyName2);
      % Ground
      if bid2 == 0
        T2 = tformzeros();
        
      % A named body
      else
        T2 = Ttree(:,:,bid2);
        
      end
      
      T = transformBetween(T2, T1);
      
      
    end
    
    
    function fext = externalForce(obj, bodyname, wrench, q)
      %% EXTERNALFORCE
      %
      % EXTERNALFORCE(OBJ, BODYNAME, WRENCH)
      %
      % EXTERNALFORCE(OBJ, BODYNAME, WRENCH, Q)
      
      
      
      % EXTERNALFORCE(OBJ, BODYNAME, WRENCH)
      % EXTERNALFORCE(OBJ, BODYNAME, WRENCH, Q)
      narginchk(3, 4);
      
      % EXTERNALFORCE(___)
      % FEXT = EXTERNALFORCE(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      bid = findBodyByName(obj, bodyname);
      
      if bid < 0
        error('Body not found');
      end
      
      % Transformation from body to world coordinates
      X = eye(6, 6);
      
      % If a configuration was given
      if nargin > 3 && ~isempty(q)
        % Reconstruct each body's coordinates
        T = forwardRNEA(obj, q);
        
        % Then calculate the adjoint transformation i -> 0 of the force
        X = Ad(tform2inv(T(:,:,bid)));
        
      end
      
      % Initialize outputs
      fext = zeros(6, obj.NumBody);
      
      % And calculate force on the body
      fext(:,bid) = permute(X, [2, 1]) * wrench;
      
    end
    
    
    function [T, eta, etadot] = forwardRNEA(obj, varargin)
      %% FORWARDRNEA
      %
      % FORWARDRNEA(OBJ, Q)
      %
      % FORWARDRNEA(OBJ, Q, QDOT)
      %
      % FORWARDRNEA(OBJ, Q, QDOT, QDDOT)
      %
      % T = FORWARDRNEA(___)
      %
      % [T, ETA] = FORWARDRNEA(___)
      %
      % [T, ETA, ETADOT] = FORWARDRNEA(___)
      
      
      
      % FORWARDRNEA(OBJ, Q)
      % FORWARDRNEA(OBJ, Q, QDOT)
      % FORWARDRNEA(OBJ, Q, QDOT, QDDOT)
      narginchk(2, 4);
      
      % T = FORWARDRNEA(___)
      % [T, ETA] = FORWARDRNEA(___)
      % [T, ETA, ETADOT] = FORWARDRNEA(___)
      nargoutchk(1, 3);
      
      [q, qdot, qddot] = validateDynamicsInputs(obj, varargin{:});
      
      % Step through the Forward Kinematics block
      [T, eta, etadot] = SMMSAlgorithms.forwardRNEA(obj, q, qdot, qddot);
      
    end
    
    
    function T = forwardKinematics(obj, varargin)
      %% FORWARDKINEMATICS
      
      narginchk(1, 2);
      
      q = validateDynamicsInputs(obj, varargin{:});
      
      T_ = forwardRNEA(obj, q);
      T = T_(:,:,end);
      
    end
    
    
    function [T, eta, etadot] = reconstructKinematics(obj, varargin)
      %% RECONSTRUCTKINEMATICS Reconstruct each body's kinematics
      %
      % RECONSTRUCTKINEMATICS(OBJ)
      %
      % RECONSTRUCTKINEMATICS(OBJ, Q)
      %
      % RECONSTRUCTKINEMATICS(OBJ, Q, QDOT)
      %
      % RECONSTRUCTKINEMATICS(OBJ, Q, QDOT, QDDOT)
      
      
      % RECONSTRUCTKINEMATICS(OBJ)
      % RECONSTRUCTKINEMATICS(OBJ, Q)
      % RECONSTRUCTKINEMATICS(OBJ, Q, QDOT)
      % RECONSTRUCTKINEMATICS(OBJ, Q, QDOT, QDDOT)
      narginchk(1, 4);
      
      % RECONSTRUCTKINEMATICS(___)
      % T = RECONSTRUCTKINEMATICS(___)
      % [T, ETA] = RECONSTRUCTKINEMATICS(___)
      % [T, ETA, ETADOT] = RECONSTRUCTKINEMATICS(___)
      nargoutchk(0, 3);
      
      % Validate inputs
      [q, qdot, qddot] = validateDynamicsInputs(obj, varargin{1:3});
      
      % Number of bodies
      nb = obj.NumBody;
      T  = tformzeros(nb);
      
      % Then transform quantities from joint right-side frame to body frame
      % [T, ETA, ETADOT] = RECONSTRUCTKINEMATICS(___)
      if nargout > 2
        [T_, eta_, etadot_] = forwardRNEA(obj, q, qdot, qddot);
        
        % Calculate absolute transformations of each body
        for ib = 1:nb
          T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
        end
        % Transform twists
        eta    = transformTwist(eta_, T_, T);
        etadot = transformTwist(etadot_, T_, T);
        
      % [T, ETA] = RECONSTRUCTKINEMATICS(___)
      elseif nargout > 1
        [T_, eta_] = forwardRNEA(obj, q, qdot, qddot);
        
        % Calculate absolute transformations of each body
        for ib = 1:nb
          T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
        end
        % Transform twists
        eta = transformTwist(eta_, T_, T);
        
      % T = RECONSTRUCTKINEMATICS(___)
      % RECONSTRUCTKINEMATICS(___)
      else
        T_ = forwardRNEA(obj, q, qdot, qddot);
        
        % Calculate absolute transformations of each body
        for ib = 1:nb
          T(:,:,ib) = tformmul(T_(:,:,ib), obj.Joint{ib}.BodyToJointTransform);
        end
        
      end
      
    end
    
    
    function [T, eta, etadot, vzeta, veta, vetadot] = tangentForwardRNEA(obj, varargin)
      %% TANGENTFORWARDRNEA
      %
      % TANGENTFORWARDRNEA(OBJ)
      %
      % TANGENTFORWARDRNEA(OBJ, Q)
      %
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT)
      %
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT)
      %
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ)
      %
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT)
      %
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
      %
      % T = TANGENTFORWARDRNEA(___)
      %
      % [T, ETA] = TANGENTFORWARDRNEA(___)
      %
      % [T, ETA, ETADOT] = TANGENTFORWARDRNEA(___)
      %
      % [T, ETA, ETADOT, VZETA] = TANGENTFORWARDRNEA(___)
      %
      % [T, ETA, ETADOT, VZETA, VETA] = TANGENTFORWARDRNEA(___)
      %
      % [T, ETA, ETADOT, VZETA, VETA, VETADOT] = TANGENTFORWARDRNEA(___)
      
      
      
      % TANGENTFORWARDRNEA(OBJ)
      % TANGENTFORWARDRNEA(OBJ, Q)
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT)
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT)
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ)
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT)
      % TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
      narginchk(1, 7);
      
      % T = TANGENTFORWARDRNEA(___)
      % [T, ETA] = TANGENTFORWARDRNEA(___)
      % [T, ETA, ETADOT] = TANGENTFORWARDRNEA(___)
      % [T, ETA, ETADOT, VZETA] = TANGENTFORWARDRNEA(___)
      % [T, ETA, ETADOT, VZETA, VETA] = TANGENTFORWARDRNEA(___)
      % [T, ETA, ETADOT, VZETA, VETA, VETADOT] = TANGENTFORWARDRNEA(___)
      nargoutchk(0, 6);
      
      % Validate input arguments and create defaults
      [ q,  qdot,  qddot] = validateDynamicsInputs(obj, varargin{1:3});
      [vq, vqdot, vqddot] = validateTangentDynamicsInputs(obj, varargin{4:end});
      
      [T, eta, etadot, vzeta, veta, vetadot] = SMMSAlgorithms.tangentForwardRNEA( ...
          obj ...
        , q, qdot, qddot ...
        , vq, vqdot, vqddot ...
      );
      
    end
    
    
    function tau = gravityTorque(obj, varargin)
      %% GRAVITYTORQUE
      %
      % GRAVITYTORQUE(OBJ, Q)
      
      
      
      % GRAVITYTORQUE(OBJ, Q)
      narginchk(2, 2);
      
      % GRAVITYTORQUE(OBJ, Q)
      % TAU = GRAVITYTORQUE(OBJ, Q)
      nargoutchk(0, 1);
      
      % Validate input arguments and create defaults
      [q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});
      
      % Call the respective dynamics algorithm
      tau = SMMSAlgorithms.inverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
      );
      
    end
    
    
    function qe = inverseKinematics(obj, T, qe0, options)
      %% INVERSEKINEMATICS
      %
      % QINV = INVERSEKINEMATICS(ROBOT, TTCP)
      %
      % QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS)
      %
      % QINV = INVERSEKINEMATICS(___, OPTIONS)
      
      
      
      % QINV = INVERSEKINEMATICS(ROBOT, TTCP)
      % QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS)
      % QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS, OPTIONS)
      narginchk(2, 4);
      
      % INVERSEKINEMATICS(___)
      % QINV = INVERSEKINEMATICS(___)
      nargoutchk(0, 1);
      
      % INVERSEKINEMATICS(OBJ, T)
      if nargin < 3 || isempty(qe0)
        % Get initial guess for joint coordinates
        qe0 = configurationHome(obj);
        
      end
      
      % INVERSEKINEMATICS(OBJ, T, QEGUESS)
      if nargin < 4 || isempty(options)
        options = {};
      end
      
      % Residual target function of the inverse kinematics Jacobian
      function [res, jac] = funIkGoal(rbt, qe, vq, Ttcp)
        % Calculate forward tangent RNEA
        [T_, ~, ~, vT_, ~, ~] = tangentForwardRNEA(rbt, qe, [], [], vq, [], []);
        
        % Change in transformation from desired to current end effector position
        dConf = tformmul(tform2inv(T_(:,:,end)), Ttcp);
        % Increment between desired and actual pose
        res = skew2vec(dConf);
        
        % Jacobian of the twists (note the minus sign because the error above is
        % T_{i}^{-1} * T_{d} so it is somewhat similar to "desired - actual"
        % thus the Jacobian of this function is "-jac(actual)"
        jac = -vT_(:,:,end);
        
      end
      
      % Options for `FMINCON`
      fopts = optimoptions( ...
          'fsolve' ...
        , 'Algorithm'               , 'levenberg-marquardt' ...
        , 'Display'                 , 'off' ...
        , 'FunctionTolerance'       , 1e-12 ...
        , 'MaxIterations'           , 50 ...
        , 'OptimalityTolerance'     , 1e-12 ...
        , 'SpecifyObjectiveGradient', true ...
        , 'StepTolerance'           , 1e-12 ...
        , options{:} ...
      );
      % Default variation: unit joint twists
      vq = eye(numel(qe0));
      
      % Find the minimum
      qe = fsolve( ...
          @(qe_) funIkGoal(obj, qe_, vq, T) ...
        , qe0 ...
        , fopts ...
      );
      
    end
    
    
    function Fc = configurationForces(obj, q, Fext)
      %% CONFIGURATIONFORCES
      %
      % CONFIGURATIONFORCES(OBJ, Q)
      %
      % CONFIGURATIONFORCES(OBJ, Q, FEXT)
      
      
      
      % CONFIGURATIONFORCES(OBJ, Q)
      % CONFIGURATIONFORCES(OBJ, Q, FEXT)
      narginchk(2, 3);
      
      % CONFIGURATIONFORCES(___)
      % FC = CONFIGURATIONFORCES(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      % CONFIGURATIONFORCES(OBJ, Q)
      if nargin < 3 || isempty(Fext)
        Fext = zeros(6, obj.NumBody);
      end
      
      % Vector of zero joint velocities and zero joint accelerations
      qz = zeros(obj.VelocityNumber, 1);
      
      % Eqn. (33) of Boyer.2021
      Fc = SMMSAlgorithms.inverseDynamics( ...
          obj ...
        , q, qz, qz ...
        , Fext ...
      );
      
    end
    
    
    function Fv = velocityForces(obj, q, qdot, Fext)
      %% VELOCITYFORCES
      %
      % VELOCITYFORCES(OBJ, Q)
      %
      % VELOCITYFORCES(OBJ, Q, QDOT)
      %
      % VELOCITYFORCES(OBJ, Q, QDOT, FEXT)
      
      
      
      % VELOCITYFORCES(OBJ, Q)
      % VELOCITYFORCES(OBJ, Q, QDOT)
      % VELOCITYFORCES(OBJ, Q, QDOT, FEXT)
      narginchk(2, 4);
      
      % VELOCITYFORCES(___)
      % FV = VELOCITYFORCES(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      % VELOCITYFORCES(OBJ, Q)
      if nargin < 3 || isempty(qdot)
        qdot = zeros(obj.VelocityNumber, 1);
      end
      
      % VELOCITYFORCES(OBJ, Q, QDOT)
      if nargin < 4 || isempty(Fext)
        Fext = zeros(6, obj.NumBody);
      end
      
      % Vector of zero joint velocities and zero joint accelerations
      qz = zeros(obj.VelocityNumber, 1);
      
      % Eqn. (34) of Boyer.2021
      Fv = SMMSAlgorithms.inverseDynamics( ...
              obj ...
            , q, qdot, qz ...
            , Fext ...
          ) + ...
          - SMMSAlgorithms.inverseDynamics( ...
              obj ...
            , q, qz, qz ...
            , Fext ...
          );
      
    end
    
    
    function C = biasForce(obj, q, qdot, Fext)
      %% BIASFORCE
      %
      % BIASFORCE(OBJ, Q)
      %
      % BIASFORCE(OBJ, Q, QDOT)
      %
      % BIASFORCE(OBJ, Q, QDOT, FEXT)
      
      
      
      % BIASFORCE(OBJ, Q)
      % BIASFORCE(OBJ, Q, QDOT)
      % BIASFORCE(OBJ, Q, QDOT, FEXT)
      narginchk(2, 4);
      
      % BIASFORCE(___)
      % C = BIASFORCE(___)
      nargoutchk(0, 1);
      
      prepareObjectForUse(obj);
      
      % BIASFORCE(OBJ, Q)
      if nargin < 3 || isempty(qdot)
        qdot = zeros(obj.VelocityNumber, 1);
      end
      
      % BIASFORCE(OBJ, Q, QDOT)
      if nargin < 4 || isempty(Fext)
        Fext = zeros(6, obj.NumBody);
      end
      
      % Eqn (6.2) of Featherstone.2008
      C = SMMSAlgorithms.inverseDynamics( ...
          obj ...
        , q, qdot, 0 * qdot ...
        , Fext ...
      );
      
    end
    
    
    function K = stiffnessMatrix(obj, varargin)
      %% STIFFNESSMATRIX
      %
      % STIFFNESSMATRIX(OBJ, Q)
      %
      % STIFFNESSMATRIX(OBJ, Q, QDOT)
      %
      % STIFFNESSMATRIX(OBJ, Q, QDOT, QDDOT)
      %
      % STIFFNESSMATRIX(OBJ, Q, QDOT, QDDOT, FEXT)
      
      
      
      % STIFFNESSMATRIX(OBJ, Q)
      % STIFFNESSMATRIX(OBJ, Q, QDOT)
      % STIFFNESSMATRIX(OBJ, Q, QDOT, QDDOT)
      % STIFFNESSMATRIX(OBJ, Q, QDOT, QDDOT, FEXT)
      narginchk(2, 5);
      
      % STIFFNESSMATRIX(___)
      % K = STIFFNESSMATRIX(___)
      nargoutchk(0, 1);
      
      % Validate input arguments and create defaults
      [q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});
      
      % Initialize Jacobian matrices
      nv     = obj.VelocityNumber;
      vq     = eye(nv, nv);
      vqdot  = zeros(nv, nv);
      vqddot = zeros(nv, nv);
      
      % Jacobian of external forces
      vfext = zeros(6, nv, obj.NumBody);
      
      % Calculate stiffness matrix based on the TIDM algorithm using appropriate
      % arguments as defined above
      [~, K] = SMMSAlgorithms.tangentInverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
        , vq, vqdot, vqddot ...
        , vfext ...
      );
      
    end
    
    
    function D = dampingMatrix(obj, varargin)
      %% DAMPINGMATRIX
      %
      % DAMPINGMATRIX(OBJ, Q)
      %
      % DAMPINGMATRIX(OBJ, Q, QDOT)
      %
      % DAMPINGMATRIX(OBJ, Q, QDOT, QDDOT)
      %
      % DAMPINGMATRIX(OBJ, Q, QDOT, QDDOT, FEXT)
      
      
      
      % DAMPINGMATRIX(OBJ, Q)
      % DAMPINGMATRIX(OBJ, Q, QDOT)
      % DAMPINGMATRIX(OBJ, Q, QDOT, QDDOT)
      % DAMPINGMATRIX(OBJ, Q, QDOT, QDDOT, FEXT)
      narginchk(2, 5);
      
      % DAMPINGMATRIX(___)
      % D = DAMPINGMATRIX(___)
      nargoutchk(0, 1);
      
      % Validate input arguments and create defaults
      [q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});
      
      % Initialize Jacobian matrices
      nv     = obj.VelocityNumber;
      vq     = zeros(nv, nv);
      vqdot  = eye(nv, nv);
      vqddot = zeros(nv, nv);
      
      % Jacobian of external forces
      vfext = zeros(6, nv, obj.NumBody);
      
      % Calculate damping matrix based on the TIDM algorithm using appropriate
      % arguments as defined above
      [~, D] = SMMSAlgorithms.tangentInverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
        , vq, vqdot, vqddot ...
        , vfext ...
      );
      
    end
    
    
    function M = massMatrix(obj, varargin)
      %% MASSMATRIX
      %
      % MASSMATRIX(OBJ, Q)
      %
      % MASSMATRIX(OBJ, Q, QDOT)
      %
      % MASSMATRIX(OBJ, Q, QDOT, FEXT)
      
      
      
      % MASSMATRIX(OBJ, Q)
      % MASSMATRIX(OBJ, Q, QDOT)
      % MASSMATRIX(OBJ, Q, QDOT, FEXT)
      narginchk(2, 5);
      
      % MASSMATRIX(___)
      % M = MASSMATRIX(___)
      nargoutchk(0, 1);
      
      % Validate input arguments and create defaults
      [q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});
      
      % Initialize Jacobian matrices
      nv     = obj.VelocityNumber;
      vq     = zeros(nv, nv);
      vqdot  = zeros(nv, nv);
      vqddot = eye(nv, nv);
      
      vfext = zeros(6, nv, obj.NumBody);
      
      % Calculate mass matrix based on the TIDM algorithm using appropriate
      % arguments as defined above. This formulation is faster than iterating
      % over all columns of M using only the IDM algorithm
      [~, M] = SMMSAlgorithms.tangentInverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
        , vq, vqdot, vqddot ...
        , vfext ...
      );
      
    end
    
    
    function tau = inverseDynamics(obj, varargin)
      %% INVERSEDYNAMICS
      %
      % INVERSEDYNAMICS(OBJ, Q)
      %
      % INVERSEDYNAMICS(OBJ, Q, QDOT)
      %
      % INVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT)
      %
      % INVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT)
      
      
      
      % INVERSEDYNAMICS(OBJ, Q)
      % INVERSEDYNAMICS(OBJ, Q, QDOT)
      % INVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT)
      % INVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT)
      narginchk(2, 5);
      
      % INVERSEDYNAMICS(___)
      % TAU = INVERSEDYNAMICS(___)
      nargoutchk(0, 1);
      
      % Validate input arguments and possibly create defaults
      [q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});
      
      % Call the respective dynamics algorithm
      tau = SMMSAlgorithms.inverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
      );
      
    end
    
    
    function [tau, vtau] = tangentInverseDynamics(obj, varargin)
      %% TANGENTINVERSEDYNAMICS
      %
      % [TAU, VTAU] = TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ)
      %
      % [TAU, VTAU] = TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT)
      %
      % [TAU, VTAU] = TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT, VQDDOT)
      %
      % [TAU, VTAU] = TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT, VQDDOT, VFEXT)
      
      
      
      % TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ)
      % TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT)
      % TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT, VQDDOT)
      % TANGENTINVERSEDYNAMICS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT, VQDDOT, VFEXT)
      narginchk(1, 9);
      
      % [TAU, VTAU] = TANGENTINVERSEDYNAMICS(___)
      nargoutchk(2, 2);
      
      % Validate input arguments and possibly create defaults
      [ q,  qdot,  qddot,  fext] = validateDynamicsInputs(obj, varargin{1:4});
      [vq, vqdot, vqddot, vfext] = validateTangentDynamicsInputs(obj, varargin{5:end});
      
      % Call the respective dynamics algorithm
      [tau, vtau] = SMMSAlgorithms.tangentInverseDynamics( ...
          obj ...
        , q, qdot, qddot ...
        , fext ...
        , vq, vqdot, vqddot ...
        , vfext ...
      );
      
    end
    
    
    function qad = jointActuation(obj, q, qdot, qddot)
      %% JOINTACTUATION
      
      
      
      % For now, there is no internal actuation supported
      qad = zeros(obj.VelocityNumber, 1);
      
    end
    
    
    function [qad, vqad] = tangentJointActuation(obj, q, qdot, qddot, vq, vqdot, vqddot)
      %% TANGENTJOINTACTUATION
      
      
      
      % For now, no internal actuation supported
      qad  = zeros(obj.VelocityNumber, 1);
      % Thus, also no tangent of the joint actuation
      vqad = zeros(obj.VelocityNumber, obj.VelocityNumber);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Sealed, Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Number of all bodies/joints
      nb = obj.NumBody;
      
      % Create "parent" and "children" arrays
      p = zeros(1, nb);
      c = cell(1, nb);
      
      % Initialize maps
      obj.PositionMap = NaN(nb, 2);
      obj.VelocityMap = NaN(nb, 2);
      % Initialize position and velocity numbers
      obj.PositionNumber = 0;
      obj.VelocityNumber = 0;
      
      % Loop over each joint
      for ij = 1:nb
        % Set up each body and joint
        setup(obj.Body{ij});
      
        % Set Map
        obj.PositionMap(ij,:) = obj.PositionNumber + [ 1 , obj.Joint{ij}.PositionNumber ];
        obj.VelocityMap(ij,:) = obj.VelocityNumber + [ 1 , obj.Joint{ij}.VelocityNumber ];
        
        % And update counters
        obj.PositionNumber = obj.PositionMap(ij,2);
        obj.VelocityNumber = obj.VelocityMap(ij,2);
        
        % Set its parent index
        p(ij) = obj.Predecessor(ij);
        % Set its children indices
        c{ij} = find(obj.Predecessor == ij);
        
      end
      
      % Assign parent and children lists
      obj.Parent   = p;
      obj.Children = c;
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      % Loop over each joint
      for ij = 1:obj.NumBody
        % Reset each body and its associated joint
        reset(obj.Body{ij});
        
      end
      
    end
    
    
    function releaseImpl(obj)
      %% RELEASEIMPL
      
      
      
      % Loop over each body-joint combination
      for ij = 1:obj.NumBody
        % Relase each body and its associated joint
        release(obj.Body{ij});
        
      end
      
    end
    
    
    [out1, out2, out3, out4] = validateDynamicsInputs(obj, varargin)
    %% VALIDATEDYNAMICSINPUTS
    % 
    % [Q, QDOT, QDDOT_TAU, F1] = VALIDATEDYNAMICSINPUTS(OBJ)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    
    
    [out1, out2, out3, out4, out5, out6, out7, out8] = validateTangentDynamicsInputs(obj, varargin)
    %% VALIDATETANGENTDYNAMICSINPUTS
    %
    % [Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_VTAU, VF1] = VALIDATETANGENTDYNAMICSINPUTS(OBJ)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU, VF1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    % 
    %   OUT5                    Description of argument OUT5
    % 
    %   OUT6                    Description of argument OUT6
    % 
    %   OUT7                    Description of argument OUT7
    % 
    %   OUT8                    Description of argument OUT8
    
    
    function bid = findBodyByHandle(obj, parent)
      %% FINDBODYBYHANDLE
      
      
      
      bid = findBodyByName(obj, parent.Name);
      
    end
    
    
    function bid = findBodyByName(obj, bname)
      %% FINDBODYBYNANE
      
      
      
      % Default output: not found
      bid = -1;
      
      % Check if ground is requested
      if strcmpi(obj.Ground.Name, bname)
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
