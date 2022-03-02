% SRC
%
% Files
%   jacobian                       - JACOBIAN Difference between coordinates of two bodies
%   residual                       - RESIDUAL Difference between coordinates of two bodies
%   jacobian                       - JACOBIAN Distance between two points on two different bodies
%   residual                       - RESIDUAL Distance between two points on two different bodies
%   jacobian                       - JACOBIAN Dot product of two vectors on two bodies
%   residual                       - RESIDUAL Dot product of two vectors on two bodies
%   jacobian                       - JACOBIAN Dot product of a vector of a body and a vector between two bodies
%   residual                       - RESIDUAL Dot product of a vector of a body and a vector between two bodies
%   jacobian                       - JACOBIAN Jacobian of a cylindrical joint constraint.
%   residual                       - RESIDUAL Constraint residual of a cylindrical joint
%   jacobian                       - JACOBIAN Jacobian of a fixed joint constraint.
%   residual                       - RESIDUAL Constraint residual of a fixed joint
%   jacobian                       - JACOBIAN Jacobian of a free joint constraint.
%   residual                       - RESIDUAL Constraint residual of a free joint
%   jacobian                       - JACOBIAN Intermediate geometric constraint: perpendicular type 1
%   residual                       - RESIDUAL Intermediate geometric constraint: perpendicular type 1
%   jacobian                       - JACOBIAN Intermediate geometric constraint: perpendicular type 2
%   residual                       - RESIDUAL Intermediate geometric constraint: perpendicular type 2
%   jacobian                       - JACOBIAN Jacobian of a revolute joint constraint.
%   residual                       - RESIDUAL Constraint residual of a revolute joint
%   jacobian                       - JACOBIAN Jacobian of a spherical joint constraint.
%   residual                       - RESIDUAL Constraint residual of a spherical joint
%   jacobian                       - JACOBIAN Jacobian of a translational joint constraint.
%   residual                       - RESIDUAL Constraint residual of a translational joint
%   basis                          - BASIS Evaluate the rod's shape function at a given path coordinate.
%   generalized_damping            - GENERALIZED_DAMPING 
%   generalized_stiffness          - GENERALIZED_STIFFNESS 
%   model2allowedstrains           - MODEL2ALLOWEDSTRAINS Turns a rod model into set of allowed strains
%   strain_decomposition           - STRAIN_DECOMPOSITION 
%   rod                            - ROD Animate the time-evolution of a rod
%   cb_timer_start                 - 
%   cb_timer_stop                  - 
%   cb_timer_update                - 
%   timer_start_figure             - 
%   timer_update_rodplot           - 
%   Body                           - BODY
%   Rod                            - ROD
%   idm                            - IDM Solve the inverse dynamics model of a rod
%   lagrangian                     - LAGRANGIAN Calculate components of the Lagrangian moel of a rod
%   tidm                           - TIDM Sovle the tangent inverse dynamics model of a rod
%   idm                            - IDM Inverse dynamics model for integral kinematics
%   tidm                           - TIDM Tangent inverse dynamics model for integral kinematics
%   idm                            - IDM Inverse dynamics model for spectral kinematics
%   tidm                           - TIDM Tangent inverse dynamics model for spectral kinematics
%   angular_strain                 - ANGULAR_STRAIN
%   gravity                        - GRAVITY
%   internal                       - INTERNAL
%   kinetic                        - KINETIC
%   linear_strain                  - LINEAR_STRAIN
%   potential                      - POTENTIAL
%   strain                         - STRAIN
%   integrate_energy               - 
%   distributed                    - DISTRIBUTED Calculate distributed forces along the rod
%   gravity                        - GRAVITY Calculate gravitational forces on the rod
%   void                           - VOID Calculate zero-forces on the rod
%   backward                       - BACKWARD 
%   forward                        - FORWARD 
%   reconstruction                 - RECONSTRUCTION 
%   splitstrain                    - SPLITSTRAIN
%   strains                        - STRAINS 
%   backward                       - BACKWARD 
%   forward                        - FORWARD 
%   reconstruction                 - RECONSTRUCTION 
%   odearguments                   - 
%   odewrapper                     - 
%   splitjp                        - 
%   splitjy0                       - 
%   backward                       - BACKWARD 
%   forward                        - FORWARD 
%   reconstruction                 - RECONSTRUCTION 
%   backward                       - BACKWARD Right-hand side of the path-backward ODE
%   backward_sensitivity           - BACKWARD_SENSITIVITY Right-hand side of the path-backward ODE
%   eta                            - ETA Differential equation of twists with respect to path coordinate
%   etadot                         - ETADOT Differential equation of accelerations with respect to path coordinate
%   forward                        - FORWARD Right-hand side of the path-forward ODE
%   forward_sensitivity            - FORWARD_SENSITIVITY Right-hand side of the path-forward ODE
%   g                              - G Differential equation of coordinate transformation with respect to path coordinate
%   jeta                           - JETA Differential equation of twists with respect to path coordinate
%   jetadot                        - ETADOT Differential equation of accelerations with respect to twists
%   jg                             - JG Differential equation of coordinate transformation with respect to path coordinate
%   jlambda                        - JLAMBDA Differential equation of accelerations with respect to twists
%   jq                             - JQ Differential equation of Quaternions with respect to path coordinate
%   jqa                            - JQA Differential equation of generalized strains with respect to path coordinate
%   jr                             - JR Differential equation of positions with respect to path coordinate
%   lambda                         - LAMBDA Differential equation of internal stresses with respect to path coordinate
%   q                              - Q Differential equation of Quaternions with respect to path coordinate
%   qa                             - QA Differential equation of generalized strains with respect to path coordinate
%   r                              - R Differential equation of positions with respect to path coordinate
%   reconstruction                 - RECONSTRUCTION Right-hand side of the path-forward ODE
%   reconstruction_sensitivity     - RECONSTRUCTION_SENSITIVITY Right-hand side of the path-forward ODE
%   mass                           - MASS 
%   rhs                            - RHS Right-hand side of first-order ODE of rod forward dynamics
%   mass                           - MASS
%   rhs                            - RHS
%   centerline                     - CENTERLINE
%   directors                      - DIRECTORS
%   frame                          - FRAME 
%   pretty                         - PRETTY Make a 3D plot of a rod pretty
%   rod                            - ROD Plot a rod object for a given state
%   shape                          - SHAPE
%   strains                        - STRAINS Plot rod strains
%   view4                          - VIEW4 Plot rod in a 4-viewport figure
%   fsolve                         - FSOLVE 
%   ode                            - ODE 
%   ChebyshevPolynomialFirstKind   - CHEBYSHEVPOLYNOMIALFIRSTKIND Chebyshev polynomial of the first kind of degree D
%   GegenbauerPolynomial           - GEGENBAUERPOLYNOMIAL Gegenbauer polynomial
%   LegendrePolynomial             - LEGENDREPOLYNOMIAL Legendre polynomial of degree D
%   Monomial                       - MONOMIAL Momonial of degree D
%   PolynomialShapeFunction        - POLYNOMIALSHAPEFUNCTION Generic class for polynomial shape functions
%   ShapeFunction                  - SHAPEFUNCTION Generic class for any FEM shape function
%   abbracket                      - ABBRACKET Alpha-Beta brackets of two vectors
%   adg                            - ADG Calculate adjoint transformation matrix
%   adginv                         - ADGINV Calculate inverse adjoint transformation matrix
%   ady                            - ADY adjoint matrix of a 6-D vector.
%   adyinv                         - ADYINV extract vector Y from adjoint matrices.
%   expSE3                         - EXPSE3 exponential mapping of a vector on SE3
%   expSO3                         - EXPSO3 exponential map of vector in SO3
%   liebrkt                        - LIEBRKT Lie bracket operation
%   logSE3                         - LOGSE3
%   logSO3                         - LOGSO3
%   tSE3                           - TSE3
%   tSO3                           - TSO3
%   delta                          - DELTA Create N-dim zero vector with a single 1 (one).
%   nwmrkcorrect                   - NWMRKCORRECT Calculate corrected solutions in Newmark-Beta scheme
%   nwmrkcorrect_so3r3             - NWMRKCORRECT_SO3R3 Newmark-Beta correction step in SO3 x R3
%   nwmrkdefaults                  - NWMRKDEFAULTS Structure of Newmark-Beta integrator default options
%   nwmrkget                       - NWMRKGET Get an option from Newmark-Beta options structure
%   nwmrkint                       - NWMRKINT Newmark-Beta integrator
%   nwmrkinterp                    - NWMRKINTERP Newmark-Beta interpolation formula
%   nwmrkpredict                   - NWMRKPREDICT Predict solutions at next time step of Newmark-Beta scheme
%   nwmrkpredict_so3r3             - NWMRKPREDICT_SO3R3 Newmark-Beta prediction step in SO3 x R3
%   nwmrkset                       - NWMRKSET Set Newmark-Beta integrator options
%   nwmrkstep                      - NWMRKSTEP Perform a single Newmark-Beta time step
%   cart2htp                       - CART2HTP Convert Cartesian coordinates to homogeneous transformation parameters
%   htp                            - HTP Make a homogeneous transformation parameter
%   htp2cart                       - HTP2CART Convert homogeneous transformation parameters into Cartesian coordinates
%   htp2quat                       - HTP2QUAT Extract quaternion from homogeneous transformation parameters
%   htp2rotm                       - HTP2ROTM Extract translation from homogeneous transformation parameters
%   htp2tform                      - HTP2TFORM Convert homogeneous transformation parameters into its transformation form
%   htp2trans                      - HTP2TRANS Extract translation from homogeneous transformation parameters
%   tform2htp                      - TFORM2HTP Convert homogeneous transformation matrix into its parameter form

