---
title: "CenturyLink Labs Goes to DockerCon 2015"
description: "DockerCon 2015 recap from the CenturyLink Labs team: the opening keynote, breakout sessions, announcements from Docker and meeting vendors."
date: 2015-07-15T13:49:28-04:00
lastmod: 2015-07-15T13:49:28-04:00
keywords: [ "docker", "containers", "dockercon", "conference" ]
tags : [ "docker", "containers", "dockercon", "conference" ]
categories : [ "docker", "containers", "conference" ]
layout: post
type:  "post"
canonical:
  link: "https://www.ctl.io/developers/blog/post/ctllabs-goes-to-dockercon-2015"
  text: "CenturyLink Developer Center Blog"
---

![Docker team and CenturyLink Labs team](https://user-images.githubusercontent.com/8188/44746404-46a9ef80-aad8-11e8-9087-6c66055a48cf.png)

It was an exciting time for us again to be attending [DockerCon 2015](http://europe-2015.dockercon.com/) this year. It was the 2nd DockerCon, and was way bigger than the first one. Our whole CenturyLink Labs team was there, excited to hear the new announcements from Docker and the rest of the community. 

The opening keynote by Ben Golub, CEO of Docker, was followed by Docker's Founder & CTO, Solomon Hykes. The keynote session was followed by a variety of [breakout tracks](http://2015.dockercon.com/agenda) taking place throughout the day. We attended numerous sessions, met with a multitude of vendors, and talked to a ton of people.

Whew, what a day. Our weary brains needed all the rest we could get for Day 2.

![Dockercon 2015 Swag](https://user-images.githubusercontent.com/8188/44746369-2d08a800-aad8-11e8-9b57-f86d8fd34294.png)

*Dockercon 2015 Swag*

I awoke on Day 2 before my alarm went off, already energized without even a cup of coffee. What a day! It started out with a bang and added even more highlights to our already amazing conference experience. We got the chance to catch-up with Solomon Hykes, Evan Hazlett and the Kitematic team. It was great to finally meet some of the Docker team members and chat face-to-face.

![Docker team and CenturyLink Labs team](https://user-images.githubusercontent.com/8188/44746404-46a9ef80-aad8-11e8-9087-6c66055a48cf.png)

*CenturyLink Labs & Docker teams at DockerCon 2015, San Francisco*

We were excited to hear more details about the various announcements mentioned during the [Day 1 Keynote](http://blog.docker.com/2015/06/dockercon-2015-keynote-videos/#more-6318), and were especially stoked to see our very own [Lorry.io](https://lorry.io/) project mentioned in the "Thank You to the Ecosystem" slide. Ben Golub shared more insight into Docker's incredible growth stats and ever increasing enterprise adoption trends for Docker.

![Ben Golub's DockerCon 2015 slide deck](https://user-images.githubusercontent.com/8188/44746667-05fea600-aad9-11e8-98ec-6f1ad969ed6a.png)

*Courtesy: Ben Golub's DockerCon 2015 slide deck*

Solomon Hykes opened with big emphasis on "Mass Innovation", with a shoutout to the developer community to help "build a software layer to make the Internet programmable". He evangelized on "Incremental Revolution", and listed out Docker Container Runtime, Docker Distribution Tools, Docker Compose, Docker Machine, and Docker Swarm as key components in the Docker tool chain.

![Solomon Hykes' DockerCon 2015 slide deck](https://user-images.githubusercontent.com/8188/44746784-4f4ef580-aad9-11e8-9fe0-8b149467e5fc.png)

*Courtesy: Solomon Hykes' DockerCon 2015 slide deck*

The key announcements from my perspective included: [Docker Experimental releases](https://github.com/docker/docker/tree/master/experimental) and the acquisition of SocketPlane, leading up to the new, much awaited, [Docker Network](http://docs.docker.com/engine/userguide/networking/), finally providing multi-host networking out of the box. [Docker Plugins](https://blog.docker.com/2015/06/extending-docker-with-plugins/), was next to be introduced with extension points for network, volume, scheduler and service discovery plugins.

Then Docker Plumbing Projects was introduced, including announcements for [Notary](https://github.com/docker/notary), Open Container Format (OCF, an universal intermediary format for OS containers) along with the [Open Container Project](http://www.opencontainers.org/), and [runC](https://runc.io/) (the universal container runtime), being an OCF reference implementation. A lot of updates to Engine, Compose, Swarm and Machine were announced as part of the next [Docker 1.7 release](http://blog.docker.com/2015/06/announcing-docker-1-7-multi-host-networking-plugins-and-orchestration-updates/).

Deepak Singh from AWS, announced that the [EC2 Container Service](http://aws.amazon.com/ecs/?tag=viglink123282-20) will be fully integrated providing native Docker Compose experience, later this year.

![With Matt Butcher of Deis/Engine Yard](https://user-images.githubusercontent.com/8188/44746975-ee73ed00-aad9-11e8-8702-0abc5f7ba1ef.png)

*With Matt Butcher of Deis/Engine Yard*

[Docker Hub 2.0](https://hub.docker.com/) (beta) was announced, featuring a new UI and improved performance, along with the next iterations of [Registry 2.0](https://docs.docker.com/registry/) and Automated Builds v2. The [Docker Trusted Registry](https://docs.docker.com/docker-trusted-registry/) (beta launched in February as Docker Hub Enterprise), with an eye towards the enterprise customers, was also announced.

Last but not the least, Evan Hazlett, showcased "Project Orca", a top-to-bottom integrated stack for Operations teams, providing an integration of Swarm, Machine and Compose to provide a seamless Run experience.

![CenturyLink Labs team at the photo booth](https://user-images.githubusercontent.com/8188/44754375-90ea9b00-aaef-11e8-8ede-14e60374d83b.png)

*CenturyLink Labs team at the photo booth*

Other really intriguing vendor stories included: VMWare previewing "Project Bonneville", a Docker runtime that works with vSphere, Google launching Container Engine beta, IBM becoming the first reseller of the Docker Trusted Registry, Microsoft announcing integration of Docker into Azure and in the next Windows Server release along with Visual Studio tooling support, and many more...

![Cluster of Raspberry Pis running Docker](https://user-images.githubusercontent.com/8188/44755076-9a293700-aaf2-11e8-8fb6-1f2e32321ed5.png)

*Cluster of Raspberry Pis running Docker*

There were so many sessions that it was hard to attend all of them, but Docker has made quite a few resources from the conference publicly available. [Slides](http://www.slideshare.net/Docker/) and videos of [Day 1](http://blog.docker.com/2015/06/dockercon-2015-videos-day-1-advanced-tech/) and [Day 2](http://blog.docker.com/2015/06/dockercon-2015-videos-day-2-docker-docker-docker/) from all the sessions at DockerCon 2015 were shared. Docker also posted a roundup of DockerCon 2015 [Day 1](https://blog.docker.com/2015/06/day-1-dockercon-2015/) and [Day 2](https://blog.docker.com/2015/06/day-2-of-dockercon-2015/).

Overall, it was an amazing conference with great announcements from Docker and the various vendors. 

I'd love to hear what your favorite session, speaker or announcement was — please share in the comments below.

