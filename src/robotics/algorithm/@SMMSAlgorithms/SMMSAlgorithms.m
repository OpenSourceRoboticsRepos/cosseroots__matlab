classdef SMMSAlgorithms < smms.internal.InternalAccess
  %% SMMSALGORITHMS
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    tau = inverseDynamics(robot, q, qdot, qddot, fext)
    
    [T, eta, etadot] = forward(robot, q, qdot, qddot)
    
  end
  
end
