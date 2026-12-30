#---------------Cluster Security Group-----------------
resource "aws_security_group" "cluster" {
  name        = "${var.name_prefix}-cluster-sg"
  description = "EKS cluster security group"
  vpc_id      = aws_vpc.gmk-vpc.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-cluster-sg"
  })
}

#---------------Nodes Security Group (Tagged for Karpenter)-----------------
resource "aws_security_group" "nodes" {
  name        = "${var.name_prefix}-nodes-sg"
  description = "EKS node security group"
  vpc_id      = aws_vpc.gmk-vpc.id

  tags = merge(var.tags, {
    Name                     = "${var.name_prefix}-nodes-sg"
    "karpenter.sh/discovery" = var.cluster_name
  })
}

#---------------Cluster Rules-----------------
resource "aws_vpc_security_group_ingress_rule" "cluster_ingress_nodes" {
  description                  = "Allow nodes to communicate with cluster API"
  security_group_id            = aws_security_group.cluster.id
  referenced_security_group_id = aws_security_group.nodes.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "cluster_egress_nodes_kubelet" {
  description                  = "Allow cluster control plane to reach nodes (kubelet/webhooks)"
  security_group_id            = aws_security_group.cluster.id
  referenced_security_group_id = aws_security_group.nodes.id
  from_port                    = 1025
  to_port                      = 65535
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "cluster_egress_nodes_https" {
  description                  = "Allow cluster control plane to reach pod webhooks on 443"
  security_group_id            = aws_security_group.cluster.id
  referenced_security_group_id = aws_security_group.nodes.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

#---------------Node Rules-----------------
resource "aws_vpc_security_group_ingress_rule" "nodes_ingress_cluster_kubelet" {
  description                  = "Allow cluster to communicate with nodes"
  security_group_id            = aws_security_group.nodes.id
  referenced_security_group_id = aws_security_group.cluster.id
  from_port                    = 1025
  to_port                      = 65535
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "nodes_ingress_cluster_https" {
  description                  = "Allow cluster control plane to reach pod webhooks on 443"
  security_group_id            = aws_security_group.nodes.id
  referenced_security_group_id = aws_security_group.cluster.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "nodes_ingress_self" {
  description                  = "Allow nodes to communicate with each other"
  security_group_id            = aws_security_group.nodes.id
  referenced_security_group_id = aws_security_group.nodes.id
  ip_protocol                  = "-1"
}

resource "aws_vpc_security_group_egress_rule" "nodes_egress_all" {
  description       = "Allow all outbound traffic from nodes"
  security_group_id = aws_security_group.nodes.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}