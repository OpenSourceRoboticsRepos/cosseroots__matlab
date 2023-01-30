classdef SMMSAlgorithms < smms.internal.InternalAccess
  %% SMMSALGORITHMS
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    tau = inverseDynamics(robot, q, qdot, qddot, fext)
    
    [tau, vtau] = tangentInverseDynamics(robot, q, qdot, qddot, fext, vq, vqdot, vqddot, vfext)
    
    [Tb, Vb, Ab] = forwardRNEA(robot, q, qdot, qddot)
    
    [Tb, Vb, Ab, vTb, vVb, vAb] = tangentForwardRNEA(robot, q, qdot, qddot, vq, vqdot, vqddot);
    
  end
  
end
